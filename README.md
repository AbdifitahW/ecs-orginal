## Steps

1. App choice will be Fider. Fider is a crowd sourcing feature request app that is built on Go. The app can be run locally via Docker or a cloud provider. I will be running this on AWS. Some of the services you will need are listed here:
 - SES 
 - RDS Postgres DB
 - DB Subnet group
 - VPC
 - Security group
 - AWS App Runner

2. Ideally I will actually be using this tool for feedback requests from youth programming. For now I will use the weeserveyouth domain. 

## VPC

Created in `us-east-1` region 

# Internet Gateway

Needs to be attaced to the VPC in order for communication to occur to the internet on the VPC. 

CLI friendly command to acheive that below

`aws ec2 attach-internet-gateway --vpc-id "vpc-028173667d0ff9f45" --internet-gateway-id "igw-0936d184787734835" --region us-east-1`

There is always a default route table that is created for local traffic for a VPC. BUT we need to create another route for all outbound traffic `0.0.0.0/0` to the internet to be sent to our newly created gateway. 


## Public Subnets

Create 2 public subnets under the 10.0.0.0/16 VPC. 
- 10.0.16.0/24 
- 10.0.32.0/24 

Something we explicitly  set is the route tables for these particular subnets within this VPC. It allows us to set the route tables we have created earlier and not have it default to the main route table in the VPC. Every subnet needs a route table.


## Private Subnets

I created 2 private subnets for our backend resources can reside in ISOLATED from the internet but still within the same Fider VPC. 
- 10.0.64.0/24 
- 10.0.128.0/24
- 10.0.129.0/24

We explicitly set the Private route tables to be associated with the private subnets. Control the flow of communication strictly like this.

## NAT Gateway

We need this NAT gateway for private instances the ability to communicate to the Internet via Outbound connections only. Putting a NAT gateway infront of out private subnet and subnet routes allows us to protect our instances in its private isolation but allow functionality of services still. 

## DB Subnet group

I needed to create 3 private subnets in order for Multi AZ to be able to work. It allows high availability by creating replicas in idle AZs and promotes them on the master failing. Just needed to select the existing private subnets we created earlier. 

## Security Groups

Two security groups created 

1. ECS 
2. RDS

Allows us to define the securing inbound and outbound rules that are needed for communication to occur between our backend services. I open prt 5432 for Postgres inbound requests on the RDS security group. 

## DNS Records

DNS for `weeserveyouth.com` is hosted on Cloudflare. These records were added by hand so SES (`us-east-1`) can send email for the domain. They are not managed in Terraform yet.

| Type | Name | Value | Purpose |
|---|---|---|---|
| MX | `fider` | `feedback-smtp.us-east-1.amazonses.com` (priority 10) | MAIL FROM: sends bounces back to SES |
| TXT | `fider` | `v=spf1 include:amazonses.com ~all` | SPF for the MAIL FROM domain |
| CNAME | `a44gcwtvgq2fqx7jwzn7tm3om3puwp4k._domainkey` | `a44gcwtvgq2fqx7jwzn7tm3om3puwp4k.dkim.amazonses.com` | DKIM |
| CNAME | `zewbkldhxzbrim5miuq6kjj2c6btk3qe._domainkey` | `zewbkldhxzbrim5miuq6kjj2c6btk3qe.dkim.amazonses.com` | DKIM |
| CNAME | `6ynjjgjvfpz3ovals25flwfgehx2acdg._domainkey` | `6ynjjgjvfpz3ovals25flwfgehx2acdg.dkim.amazonses.com` | DKIM |

The app will be served from `feedback.weeserveyouth.com` (record not created yet). It can't use `fider.weeserveyouth.com`, because that name already has the MX and TXT records above and a CNAME can't share a name with other records.


