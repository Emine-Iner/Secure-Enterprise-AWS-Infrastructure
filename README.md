# Secure Enterprise AWS Infrastructure with Terraform

A production-inspired AWS infrastructure project built with Terraform, focused on secure networking, private workloads, high availability, container deployment, monitoring, and audit logging.

## Project Overview

This project deploys a secure AWS environment in the Sydney region (`ap-southeast-2`).

The application runs on private EC2 instances managed by an Auto Scaling Group across multiple Availability Zones.

Public traffic enters through an Application Load Balancer, while administrative access is handled through AWS Systems Manager instead of SSH.

## Architecture Diagram

```mermaid
flowchart TB

    USER[Internet Users]

    subgraph AWS["AWS - ap-southeast-2"]

        IGW[Internet Gateway]

        subgraph VPC["Custom VPC - 10.20.0.0/16"]

            subgraph PUB["Public Subnets - Multi-AZ"]
                ALB[Application Load Balancer]
            end

            TG[Target Group]

            subgraph PRIV["Private Subnets - Multi-AZ"]
                EC2A[EC2 - AZ A<br/>Docker / Nginx]
                EC2B[EC2 - AZ B<br/>Docker / Nginx]
            end

            ASG[Auto Scaling Group]

            subgraph ENDPOINTS["VPC Endpoints"]
                SSM[AWS Systems Manager]
                SSMMSG[SSM Messages]
                ECRAPI[ECR API]
                ECRDKR[ECR Docker]
                S3EP[S3 Gateway]
            end

        end

        ECR[Amazon ECR]
        FLOW[VPC Flow Logs]
        CW[CloudWatch]
        SNS[SNS Email Alerts]
        CT[CloudTrail]
        S3LOGS[Encrypted S3 Audit Logs]

    end

    USER --> IGW
    IGW --> ALB
    ALB --> TG

    TG --> EC2A
    TG --> EC2B

    ASG --> EC2A
    ASG --> EC2B

    EC2A --> SSM
    EC2B --> SSM

    EC2A --> ECRAPI
    EC2A --> ECRDKR
    EC2B --> ECRAPI
    EC2B --> ECRDKR

    ECRAPI --> ECR
    ECRDKR --> ECR
    S3EP --> ECR

    FLOW --> CW
    CW --> SNS

    CT --> S3LOGS 
```

## Security Design

- Application EC2 instances run only in private subnets
- EC2 instances do not have public IP addresses
- SSH port 22 is not exposed
- AWS Systems Manager Session Manager is used for administration
- Application instances accept HTTP traffic only from the ALB security group
- IAM roles are used instead of static AWS credentials
- ECR access is pull-only for application instances
- IMDSv2 is required
- VPC endpoints provide private access to required AWS services


## Network Design

- Region: `ap-southeast-2`
- VPC CIDR: `10.20.0.0/16`
- 2 public subnets
- 2 private subnets
- Multi-AZ deployment
- Internet Gateway for public subnets
- Separate public and private route tables
- No NAT Gateway in the current design

### Subnet Plan

```text
Public Subnet A    10.20.1.0/24
Public Subnet B    10.20.2.0/24

Private Subnet A   10.20.11.0/24
Private Subnet B   10.20.12.0/24
```

## IAM & Access

- EC2 instances use an IAM instance profile
- AWS Systems Manager permissions are attached to the EC2 role
- ECR access is limited to image pull operations
- No static AWS access keys are stored on EC2 instances
- Administrative access is performed through Session Manager
- SSH keys and bastion hosts are not required


## Container Deployment

- The application is packaged as a Docker image
- The image is stored in a private Amazon ECR repository
- ECR image scanning is enabled
- EC2 instances authenticate to ECR using IAM permissions
- Application instances pull the image through private AWS connectivity
- Docker runs the Nginx application on port 80


## Auto Scaling & High Availability

- EC2 instances are created from a Launch Template
- The application tier is managed by an Auto Scaling Group
- Instances are distributed across two private subnets
- The deployment spans multiple Availability Zones
- Desired capacity is set to 2 instances
- Minimum capacity is 1 instance
- Maximum capacity is 2 instances
- New instances automatically install Docker and start the application container
- The Application Load Balancer sends traffic only to healthy targets


## Monitoring & Logging

- VPC Flow Logs capture both accepted and rejected network traffic
- Flow logs are delivered to CloudWatch Logs
- CloudWatch log retention is set to 14 days
- ALB target health is monitored using the `UnHealthyHostCount` metric
- A CloudWatch alarm detects unhealthy application targets
- Amazon SNS sends email notifications when the alarm enters the ALARM state
- AWS CloudTrail records management activity
- CloudTrail logs are stored in a private encrypted S3 bucket
- CloudTrail log file validation is enabled


## Validation & Testing

The infrastructure was deployed and tested successfully.

Validation included:

- Terraform formatting and validation
- Terraform plan review before deployment
- Verification that application EC2 instances had no public IP addresses
- Successful AWS Systems Manager Session Manager access
- Successful Docker installation and container execution
- Successful ECR authentication and image pull
- Successful ALB browser access over HTTP
- Verification of healthy ALB targets
- Verification of Auto Scaling instances across private subnets
- Verification of VPC Flow Log delivery to CloudWatch
- Observation of real `ACCEPT` and `REJECT` network records
- CloudWatch alarm validation
- Successful SNS email notification test
- CloudTrail logging verification


## Troubleshooting

During the project, several real infrastructure issues were identified and resolved:

- AWS CLI region mismatch
- Missing Session Manager plugin
- Private EC2 AWS service connectivity
- ALB HTTP vs HTTPS access issue
- Target group draining during deregistration
- VPC Flow Log delivery delay
- SNS subscription state drift
- S3 bucket naming length limit
- Terraform lifecycle configuration warning
- Git repository cleanup before commit


## Future Improvements

- Add HTTPS using AWS Certificate Manager
- Redirect HTTP traffic to HTTPS
- Integrate AWS WAF
- Add GuardDuty
- Create a CloudWatch dashboard
- Add dynamic Auto Scaling policies
- Use customer-managed KMS keys
- Restrict outbound security group rules further
- Add GitHub Actions CI/CD
- Use versioned Docker image tags instead of `latest`


## Project Status

Infrastructure deployed and validated successfully.

This project demonstrates secure AWS architecture, Terraform, private networking, container deployment, Auto Scaling, monitoring, alerting, and audit logging.
