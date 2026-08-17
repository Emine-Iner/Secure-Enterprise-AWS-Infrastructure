# IP Address Plan

## VPC

10.20.0.0/16

## Public Subnets

Public Subnet A: 10.20.1.0/24  
Public Subnet B: 10.20.2.0/24

## Private Subnets

Private Subnet A: 10.20.11.0/24  
Private Subnet B: 10.20.12.0/24

## Design Notes

- Public subnets host the Application Load Balancer
- Private subnets host application EC2 instances
- The architecture spans multiple Availability Zones
- Private application instances do not receive public IP addresses
- Public and private subnets use separate route tables
