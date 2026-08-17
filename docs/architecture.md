# Architecture

## Overview

This project deploys a secure AWS application environment in the Sydney region (`ap-southeast-2`).

The architecture separates public entry points from private application workloads and uses multiple Availability Zones for higher availability.

## Traffic Flow

Internet users connect to an internet-facing Application Load Balancer.

The ALB forwards traffic to a Target Group containing application instances managed by an Auto Scaling Group.

The application instances run in private subnets and host a Docker-based Nginx application.

## High-Level Architecture

Internet
   |
   v
Internet Gateway
   |
   v
Application Load Balancer
(Public Subnet A / Public Subnet B)
   |
   v
Target Group
   |
   v
Auto Scaling Group
   |
   +--> Private EC2 - AZ A
   |       |
   |       v
   |   Docker / Nginx
   |
   +--> Private EC2 - AZ B
           |
           v
       Docker / Nginx

## Network Architecture

The custom VPC uses the CIDR block:

10.20.0.0/16

Public subnets:

- Public Subnet A: 10.20.1.0/24
- Public Subnet B: 10.20.2.0/24

Private subnets:

- Private Subnet A: 10.20.11.0/24
- Private Subnet B: 10.20.12.0/24

The public subnets have a route to the Internet Gateway.

The private subnets do not have a default internet route.

## Application Tier

Application EC2 instances are created using an EC2 Launch Template and managed by an Auto Scaling Group.

The application tier:

- Runs only in private subnets
- Does not use public IP addresses
- Does not expose SSH
- Accepts HTTP traffic only from the Application Load Balancer
- Uses AWS Systems Manager for administration
- Runs the application inside Docker containers

## Private AWS Connectivity

Because the application instances do not use a NAT Gateway, VPC endpoints provide access to required AWS services.

Implemented endpoints include:

- AWS Systems Manager
- Systems Manager Messages
- Amazon ECR API
- Amazon ECR Docker Registry
- Amazon S3 Gateway Endpoint

## Container Flow

Application source
   |
   v
Docker build
   |
   v
Private Amazon ECR
   |
   v
VPC Endpoints
   |
   v
Private EC2 Instances
   |
   v
Docker / Nginx

## Monitoring Architecture

VPC Flow Logs
   |
   v
CloudWatch Logs

ALB Target Health
   |
   v
CloudWatch Alarm
   |
   v
SNS Topic
   |
   v
Email Notification

## Audit Architecture

AWS Management Activity
   |
   v
CloudTrail
   |
   v
Private Encrypted S3 Bucket

## Availability

The architecture uses two Availability Zones.

The Application Load Balancer spans both public subnets.

The Auto Scaling Group can place application instances across both private subnets.

This reduces dependency on a single Availability Zone or EC2 instance.
