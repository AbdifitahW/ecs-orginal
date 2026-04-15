# ECSv1 Minimum Requirements

To be clear if any of these are missing you'll be asked to complete it first before review

## REPOSITORY
Your repo structure must contain:

- A proper README.md
- App source code
- Your own Dockerfile (not copied elsewhere)
- Terraform code using modules
- CI/CD pipeline definitions

## README

Your README must include:

- Project Overview
- App Demo (with HTTPS visible in the browser)
- Local Setup
- Architecture Diagram (Must show: different scopes, VPC, subnets, ALB, ECS, ECR, ACM..etc)
- Project Structure
- Pipeline Screenshots (all pipelines should show working)

## INFRASTRUCTURE

Most resources must be created using Terraform (with some exceptions)

### Minimum requirements:

- Custom VPC
- Subnets
- ECS (Fargate or EC2)
- Application Load Balancer
- HTTPS using ACM
- Certificate created automatically via Terraform
- Terraform modules (no single giant file)
- Terraform State (Mandatory)

### Terraform State Requirements:

- Remote backend (S3)
- State locking through S3 native (best and easier) OR DynamoDB (deprecated)
- No backend = sent back.

## CICD

- Application Pipeline -> Pushes image to ECR
- Terraform Pipeline -> Deploy infrastructure
- Terraform Destroy Pipeline -> Destroys infrastructure

If any of the above pipelines are missing you'll be required to do it first.

## RECOMMENDED:

Terraform Plan Pipeline -> Validation, linting, security pipelines, terraform plan

## FAIL CHECKLIST

You will be sent back if you have:

-  No README or weak README
-  No architecture diagram
-  Hardcoded secrets
-  No Terraform backend
-  No state locking
-  No Domain
-  No Modules
-  No HTTPS
-  No pipelines/failed pipelines
-  Copied Dockerfile
-  Obvious AI content
