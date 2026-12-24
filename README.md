# Tech Challenge 1 — CI/CD Pipeline with Docker, GitHub Actions, and Amazon ECS

![AWS](https://img.shields.io/badge/Cloud-AWS-orange)
![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA)
![Docker](https://img.shields.io/badge/Container-Docker-2496ED)
![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF)
![Amazon ECS](https://img.shields.io/badge/Runtime-ECS_Fargate-FF9900)

## Project Overview

This project implements an end-to-end CI/CD workflow for a small Python Flask application. The application is containerized with Docker, stored in Amazon Elastic Container Registry (ECR), and deployed to Amazon Elastic Container Service (ECS) using AWS Fargate.

Terraform provisions the AWS infrastructure. GitHub Actions automates the build and deployment process when changes are pushed to the `main` branch. GitHub Actions authenticates to AWS using OpenID Connect (OIDC), avoiding long-lived AWS access keys in GitHub repository secrets.

The application is exposed through an internet-facing Application Load Balancer (ALB).

## Objectives

- Build a Flask application with an application route and health endpoint.
- Package the application with Docker and publish the image to Amazon ECR.
- Provision AWS infrastructure using Terraform.
- Configure GitHub Actions for automated CI/CD.
- Use GitHub OIDC for temporary AWS credentials.
- Deploy the container to ECS Fargate behind an ALB.
- Verify the application and its load-balancer health check.

## Solution Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|Push to main| GH[GitHub Repository]
    GH --> GA[GitHub Actions Workflow]
    GA -->|OIDC Assume Role| IAM[AWS IAM Role]
    GA -->|Build and Push| ECR[Amazon ECR]
    ECR --> ECS[ECS Fargate Service]
    User[Browser] -->|HTTP :80| ALB[Application Load Balancer]
    ALB -->|HTTP :3000| ECS
    TF[Terraform] -. provisions .-> IAM
    TF -. provisions .-> ECR
    TF -. provisions .-> ECS
    TF -. provisions .-> ALB
```

### Request and deployment flow

1. A code change is pushed to the GitHub `main` branch.
2. GitHub Actions checks out the source and assumes the AWS deployment role through OIDC.
3. The workflow builds a Docker image for the target ARM64 runtime.
4. The image is tagged and pushed to Amazon ECR.
5. The workflow registers an updated ECS task definition and updates the ECS service.
6. The ALB routes incoming HTTP requests to the healthy Fargate task.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python / Flask | Application routes and web response |
| Gunicorn | Production WSGI server |
| Docker | Container packaging |
| Amazon ECR | Private container image registry |
| Amazon ECS / AWS Fargate | Managed container runtime |
| Application Load Balancer | Public HTTP entry point and health checks |
| Terraform | Infrastructure as Code |
| GitHub Actions | Automated build and deployment |
| GitHub OIDC / AWS IAM | Short-lived AWS authentication |
| AWS VPC | Networking, subnets, routing, and security groups |

## Application Endpoints

| Route | Purpose | Expected result |
|---|---|---|
| `/` | Main application endpoint | `Hello from CI/CD Pipeline!` |
| `/health` | Container and ALB health check | HTTP 200 with `{"status":"healthy"}` |

The application listens on port `3000` inside the container. The ALB accepts HTTP traffic on port `80` and forwards requests to the application target.

## AWS Infrastructure

Terraform defines the infrastructure used by the application, including:

- VPC and public subnets across Availability Zones
- Internet gateway and route tables
- Security groups
- Amazon ECR repository (`tech-challenge-1`)
- ECS cluster, task definition, and service
- Fargate task execution and application IAM roles
- Application Load Balancer, target group, and listener
- GitHub OIDC provider and deployment role

**Region:** `us-east-1` (US East – N. Virginia)

The demo configuration assigns public IP addresses to Fargate tasks in public subnets to avoid NAT Gateway charges. This was a cost-conscious learning configuration, not a production network design.

## CI/CD Workflow

The GitHub Actions workflow performs the following stages:

1. Checkout source code.
2. Configure AWS credentials through GitHub OIDC.
3. Authenticate to Amazon ECR.
4. Build the container image.
5. Tag and push the image to ECR.
6. Retrieve the current ECS task definition and update its image.
7. Register the new task definition revision.
8. Update the ECS service and wait for deployment stability.

The deployment workflow uses the repository's `.github/workflows/deploy.yml`.

## Verification Results

The project was verified through:

- Successful GitHub Actions deployment workflow.
- ECS service status showing one desired and one running task.
- Completed ECS rollout.
- Healthy ALB target group.
- HTTP 200 response from the public application endpoint.
- Successful responses from `/` and `/health`.

### Deployment endpoint recorded during project validation

`http://tech-challenge-alb-1397604712.us-east-1.elb.amazonaws.com`

The endpoint is included as the deployment address recorded during validation; its current availability may change.

## Repository Structure

```text
tech-challenge-1/
├── .github/
│   └── workflows/
│       └── deploy.yml
├── app/
│   ├── app.py
│   └── requirements.txt
├── infra/
│   ├── alb.tf
│   ├── ecs-service.tf
│   ├── ecs.tf
│   ├── github-actions.tf
│   ├── iam.tf
│   ├── main.tf
│   └── networking.tf
├── Dockerfile
└── .gitignore
```

## Security and Repository Hygiene

- GitHub Actions authenticates through OIDC rather than storing long-lived AWS access keys.
- Terraform state files, `.tfvars`, plans, `.terraform/`, `.env`, virtual environments, and macOS `.DS_Store` files are excluded from Git.
- Gitleaks scans of the project files and Git history reported no detected leaks during the repository review.

## Lessons Learned

- How a source-code push can trigger an automated deployment.
- How ECR, ECS Fargate, and an ALB work together to deliver a containerized application.
- How Terraform makes infrastructure repeatable and reviewable.
- How to configure GitHub OIDC trust and troubleshoot IAM subject conditions.
- How to use health checks and ECS rollout status to validate deployment success.

## Repository

[GitHub — eddydawn/tech-challenge-1](https://github.com/eddydawn/tech-challenge-1)

> **Access note:** This repository is private. Reviewers need to be granted repository access separately.

## Operational Notes

AWS resources such as ECS Fargate tasks, ALB, EC2/network resources, ECR storage, and CloudWatch can incur charges. Before running Terraform against an existing environment, review the configuration and `terraform plan`. Do not run `terraform destroy` unless you intend to delete the resources.
