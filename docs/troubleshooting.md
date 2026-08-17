# Troubleshooting

## AWS CLI Region Mismatch

### Issue

AWS CLI commands initially returned no EC2 or Systems Manager results.

### Cause

The AWS CLI default region was configured as `us-east-1`, while the infrastructure was deployed in `ap-southeast-2`.

### Resolution

The correct region was specified explicitly and the default AWS CLI region was updated.

---

## Session Manager Plugin Missing

### Issue

Starting a Systems Manager session returned an error indicating that the Session Manager plugin was not installed.

### Resolution

The Session Manager plugin was installed on the Kali Linux environment.

After installation, the private EC2 instance was accessed successfully through AWS Systems Manager.

---

## Private EC2 and STS Connectivity

### Issue

Running `aws sts get-caller-identity` from the private EC2 instance did not return the expected account information.

### Cause

The private subnet had no NAT Gateway and no STS VPC endpoint.

### Resolution

The EC2 Instance Metadata Service was used to retrieve the AWS account ID without requiring internet access.

IMDSv2 was used with a metadata token.

---

## ALB HTTP vs HTTPS

### Issue

The Application Load Balancer DNS address initially did not load in the browser.

### Cause

The address was opened using HTTPS, while the ALB listener was configured only for HTTP on port 80.

### Resolution

The ALB DNS address was opened using HTTP and the application loaded successfully.

---

## Target Group Draining

### Issue

After removing the manually registered EC2 instance from the target group, the instance remained temporarily visible as `draining`.

### Cause

The ALB was allowing existing connections to complete before fully deregistering the target.

### Resolution

After the deregistration delay completed, only the Auto Scaling instances remained registered and healthy.

---

## VPC Flow Log Delivery Delay

### Issue

The CloudWatch log group initially contained no VPC Flow Log streams.

### Resolution

After allowing time for delivery and generating additional application traffic, ENI-based log streams appeared.

Both `ACCEPT` and `REJECT` records were successfully observed.

---

## SNS Subscription State Drift

### Issue

The SNS email subscription was accidentally removed after confirmation.

Terraform still tracked the subscription in its state.

### Resolution

The subscription was removed from Terraform state and recreated.

The new email subscription was then confirmed successfully.

---

## CloudTrail S3 Bucket Name Length

### Issue

Terraform returned an error because the CloudTrail S3 bucket name exceeded the S3 bucket-name length limit.

### Resolution

The bucket naming convention was shortened while keeping the AWS account ID for uniqueness.

---

## S3 Lifecycle Warning

### Issue

Terraform produced a lifecycle configuration warning because no filter or prefix was explicitly configured.

### Resolution

An empty filter block was added so the lifecycle rule applies to all objects in the CloudTrail bucket.

---

## Git Repository Cleanup

### Issue

Several accidental files were created while running terminal commands.

A duplicate root-level security group file was also discovered.

### Resolution

The accidental files and duplicate configuration were removed before staging the repository.

Terraform state, local variables, provider cache files, and saved plans remain excluded through `.gitignore`.
