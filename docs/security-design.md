# Security Design

## Security Objectives

The security design focuses on reducing unnecessary exposure, limiting access between components, avoiding static credentials, and improving visibility across the AWS environment.

## Private Application Tier

Application EC2 instances are deployed only inside private subnets.

- No public IP addresses
- No direct internet exposure
- No SSH port 22
- Application traffic accepted only from the Application Load Balancer

## Security Groups

### ALB Security Group

Allows HTTP traffic from the internet on TCP port 80.

### Application Security Group

Allows TCP port 80 only from the ALB security group.

### VPC Endpoint Security Group

Allows HTTPS traffic on TCP port 443 from the application security group.

## Administrative Access

AWS Systems Manager Session Manager is used instead of SSH.

This avoids:

- Public SSH exposure
- SSH key management
- Bastion hosts
- Public IP requirements for administration

## IAM

EC2 instances use an IAM instance profile.

Permissions include:

- Systems Manager managed-instance access
- Pull-only access to Amazon ECR

Static AWS access keys are not stored on EC2 instances.

## Private AWS Service Connectivity

Private EC2 instances use VPC endpoints for access to:

- AWS Systems Manager
- Systems Manager Messages
- Amazon ECR API
- Amazon ECR Docker Registry
- Amazon S3

The application tier does not require a NAT Gateway for these services.

## Instance Metadata Security

The Launch Template requires IMDSv2.

This prevents reliance on unauthenticated IMDSv1 metadata requests.

## Container Security

The application image is stored in a private Amazon ECR repository.

- Image scanning is enabled
- EC2 permissions are pull-only
- No registry credentials are stored in the application

## Monitoring

VPC Flow Logs capture accepted and rejected network traffic.

CloudWatch monitors ALB target health.

Amazon SNS sends email notifications when the unhealthy target alarm enters the ALARM state.

## Audit Logging

AWS CloudTrail records AWS management activity.

CloudTrail logs are stored in a dedicated S3 bucket with:

- Block Public Access
- Server-side encryption
- Restricted bucket permissions
- Log file validation
- 30-day lifecycle expiration

## Sensitive Data

Sensitive local files are excluded from GitHub.

These include:

- terraform.tfvars
- Terraform state files
- Terraform provider cache
- Saved Terraform plans

No AWS access keys or secret keys are stored in the repository.

## Current Limitations

The current ALB listener uses HTTP on port 80 for demonstration purposes.

Future security improvements can include:

- HTTPS with AWS Certificate Manager
- HTTP to HTTPS redirection
- AWS WAF
- GuardDuty
- Customer-managed KMS keys
- More restrictive outbound security group rules
