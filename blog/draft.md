I decided to document my project of self deploying Fider on AWS with DevOps best practices in mind. Fider is a feature feedback tool use to garner interest on newly released improvements or updates to an application. We are planning to use a bit differently to garner feedback and future programming interests here at WEE Serve Youth.

One thing Unique about this initiative is we are planning to take full advantage of the AWS Non Profit program which allows small to large organizations take advantage of AWS services with the use of credits. Take a look at techsoup page to dive into all the discounted and Free initiatives that are available.


The fider app comprises of a few main services, a database for backend storage, a mail server for email messages, and object store for static images. We will be using PostgresSQL on RDS, SES, and S3 to support our App. 

---

# Notes for LinkedIn posts

Decisions I made or thought through along the way. Rough notes, to be rewritten as posts later.

## 1. S3: versioning, delete markers and lifecycle rules

**Decision:** turn on versioning for the bucket that stores Fider's uploads, and expire old versions after 30 days.

**Why version it if Fider has no restore button?**
- Fider's S3 code never asks for old versions, so users can't restore a file from the app. I haven't tested all of Fider yet, and it could be added later.
- It's a safety net for me as the operator: a bug, a bad script, or me deleting the wrong file.
- Fider's IAM user can delete objects but not object *versions*, so leaked keys couldn't permanently erase the history.
- It's a standard practice and costs next to nothing for small images.

**How I picture it: a stack**
- Each upload to the same key puts a new version on top. S3 serves whatever is on top.
- A delete doesn't erase anything. It puts an empty "delete marker" on top, so the file looks gone (404).
- To restore the file, remove the marker. The most recent version is back on top.

**Why 30 days and not forever?** I see no reason to keep a deleted image longer than that in a feedback app. 30 days is enough time to notice a mistake, and storage doesn't grow forever.

**Cleaning up the markers:** once the old versions expire, the marker is left hiding nothing (an "expired object delete marker"). It costs almost nothing, but a lifecycle rule can remove it.
- [x] TODO: add this to the lifecycle rule
- Gotcha: `days` in the same `expiration` block does something very different. It expires *live* files.

**What it doesn't protect me from**
- Deleting the bucket. `force_destroy = true` removes every file and every version. Good for testing, to be turned off for production.
- The database side. Fider tracks attachments in Postgres, so restoring the file alone may not bring it back in the UI.

**Post idea:** "Deleting a file in S3 doesn't always delete it."

## 2. GitHub Actions to AWS with no stored keys (OIDC)

**Decision:** the pipeline assumes an IAM role using a short-lived GitHub token. There are no AWS access keys in GitHub.

- The token carries claims: `iss` (who made it), `aud` (who it's for) and `sub` (which repo and branch).
- `sub` is the one that matters most. Every GitHub Actions token has the same issuer, so without checking `sub`, other people's repos could match.
- My role only trusts the `main` branch of my repo, and it can only push to one ECR repository.
- A fork can't use it, because its `sub` has a different repo name.

**Post idea:** explain the token exchange with a diagram. This took me a few tries to understand.

## 3. Running the container as a non-root user

**Decision:** add a `fider` user to the Dockerfile and run the app as that user.

- I was worried it would break the app, so I tested it locally with Docker Compose first.
- What caught me out: I created the user, but `docker exec` still showed root. Creating a user doesn't switch to it. The `USER` line was missing.
- Uploads go to S3 and data goes to Postgres, so the app doesn't need to write much to local disk.
- The only time the apps writes to disk is when the `LOG_LEVEL` is set to `debug`

**Post idea:** "I created a non-root user and my container was still running as root."

## 4. Building images only when something changed

**Decision:** ECR tags are immutable, images are tagged with the commit SHA, and the workflow only runs when the image could have changed.

- I first planned to build the tag from the last commit that touched the Dockerfile or the app.
- A `paths` filter on `Dockerfile`, `app` and the workflow file was simpler, with `github.sha` as the tag.
- Immutable tags mean a tag always points to the same image, but pushing the same tag twice fails.
- I added layer caching with Buildx. The first run was slower because it was filling the cache (4m21s, against about 1m50s before).
- [ ] TODO: compare a second run before claiming that caching helped

## 5. Fider as a git submodule

**Decision:** point to Fider's repo at a specific commit instead of copying its code into mine.

- I'm deploying Fider, not changing it. My repo stays focused on infrastructure.
- Upgrading is one deliberate, reviewable change.
- Gotchas: my first attempt had no `.gitmodules` file, so `app/` was empty for anyone cloning. CI also skips submodules unless you ask for them.

## 6. One NAT gateway instead of three

**Decision:** one NAT gateway shared by all three private subnets.

- Each one is roughly $32 a month before data, so three is about $100.
- Trade-off: if that availability zone goes down, all the private subnets lose outbound internet.
- With one NAT, one private route table is enough. Separate tables only matter with a NAT per zone.
- I also apply, test and destroy while building, so nothing sits there costing money.

**Post idea:** cost against availability for a nonprofit running on credits.

## 7. Security groups that reference each other

**Decision:** ALB to ECS to RDS, with each group allowing the next group instead of an IP range.

- The database only accepts port 5432 from the ECS tasks.
- ECS and RDS share the same private subnets. That's fine, because the security groups do the separating.
- A third set of subnets just for the database would be stricter, but I didn't need it here.

## 8. SES: bringing existing resources into code

**Decision:** import the email identity I'd already made in the console, but create a new configuration set instead of importing the old one.

- The old one was called `my-first-configuration-set`. Importing it felt like a loose end, and it can't be renamed.
- Order matters: create the new one, switch over, then delete the old one, so email keeps working.
- The plan kept showing a change that wasn't real, because AWS returned `0` where my code had nothing set. Setting the default explicitly (14 hours) fixed it.
- DNS lesson: `fider.weeserveyouth.com` already has MX and TXT records for email, so it can't also be a CNAME. The app will use `feedback.weeserveyouth.com`.

## 9. OpenTofu and Terragrunt

**Decision:** stay with OpenTofu, run it through Terragrunt, and pin both versions in `mise.toml`.

- I had Terraform and OpenTofu both installed, so I set `tofu` explicitly in `root.hcl`. Mixing them on the same state is risky.
- Terragrunt works out the order (VPC, then security groups, then RDS), and mock outputs let me plan before anything exists.
- State is in S3 with native locking, so there's no DynamoDB table.

## 10. IAM users where I'd have preferred a role

**Decision:** Fider gets its own IAM user for S3 and another for SES, with the keys stored as SecureStrings in SSM.

- An ECS task role would be better because there are no long-lived keys, but Fider's S3 code only accepts static keys.
- So I kept the permissions narrow: one bucket for one user, sending email for the other.
- Trade-off to be honest about: the keys also end up in the Terraform state, so access to the state bucket matters.

## Still open
- Fider runs its database migrations every time a container starts. What happens when two tasks start together?
