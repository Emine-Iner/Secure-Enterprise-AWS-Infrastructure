resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_name}-${var.environment}-"
  image_id      = data.aws_ssm_parameter.al2023_ami.value
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm.name
  }

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e

    dnf install -y docker
    systemctl enable --now docker

    TOKEN=$(curl -s -X PUT \
      "http://169.254.169.254/latest/api/token" \
      -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

    ACCOUNT_ID=$(curl -s \
      -H "X-aws-ec2-metadata-token: $TOKEN" \
      http://169.254.169.254/latest/dynamic/instance-identity/document \
      | grep accountId \
      | cut -d '"' -f4)

    REGISTRY="$ACCOUNT_ID.dkr.ecr.${var.aws_region}.amazonaws.com"
    REPOSITORY="${var.project_name}-${var.environment}-app"

    aws ecr get-login-password --region ${var.aws_region} \
      | docker login --username AWS --password-stdin $REGISTRY

    docker pull $REGISTRY/$REPOSITORY:latest

    docker run -d \
      --restart unless-stopped \
      --name secure-enterprise-app \
      -p 80:80 \
      $REGISTRY/$REPOSITORY:latest
  EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = merge(local.common_tags, {
      Name = "${var.project_name}-${var.environment}-asg-app"
    })
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-launch-template"
  })
}


resource "aws_autoscaling_group" "app" {
  name = "${var.project_name}-${var.environment}-asg"

  min_size         = 1
  desired_capacity = 2
  max_size         = 2

  vpc_zone_identifier = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  target_group_arns = [
    aws_lb_target_group.app.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-${var.environment}-asg-app"
    propagate_at_launch = true
  }
}
