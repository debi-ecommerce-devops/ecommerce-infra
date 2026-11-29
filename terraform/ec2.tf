data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "ec2_s3_access" {
  name = "${var.project_name}-s3-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ]
      Resource = [
        aws_s3_bucket.ecommerce_assets.arn,
        "${aws_s3_bucket.ecommerce_assets.arn}/*"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_launch_template" "ecommerce_nodes" {
  name_prefix   = "${var.project_name}-node-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.ec2_instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      volume_size           = 30
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              set -euxo pipefail

              # Configure 2GB Swap for smooth multi-container builds
              if [ ! -f /swapfile ]; then
                fallocate -l 2G /swapfile
                chmod 600 /swapfile
                mkswap /swapfile
                swapon /swapfile
                echo '/swapfile none swap sw 0 0' >> /etc/fstab
              fi

              apt-get update -y
              apt-get install -y ca-certificates curl git docker.io docker-compose-v2
              systemctl enable --now docker
              usermod -aG docker ubuntu

              mkdir -p /opt/depi-project
              cd /opt/depi-project
              for repo in users-api products-api orders-api api-gateway ecommerce-frontend ecommerce-infra; do
                rm -rf "$${repo}"
                git clone --depth 1 "https://github.com/debi-ecommerce-devops/$${repo}.git"
              done

              cat <<ENVEOF > /opt/depi-project/ecommerce-infra/.env
              USERS_DB_HOST=${aws_db_instance.users_postgres.address}
              POSTGRES_USER=${var.postgres_master_username}
              POSTGRES_PASSWORD=${var.postgres_master_password}
              PRODUCTS_DB_HOST=${aws_db_instance.products_mysql.address}
              MYSQL_USER=${var.mysql_master_username}
              MYSQL_ROOT_PASSWORD=${var.mysql_master_password}
              GATEWAY_BASE_URL=http://${aws_lb.ecommerce_alb.dns_name}
              ENVEOF

              cd /opt/depi-project/ecommerce-infra
              docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up --build -d
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-app-node"
    }
  }
}

resource "aws_autoscaling_group" "ecommerce_asg" {
  name                      = "${var.project_name}-asg"
  min_size                  = 1
  max_size                  = 3
  desired_capacity          = 1
  vpc_zone_identifier       = aws_subnet.public[*].id
  health_check_type         = "EC2"
  health_check_grace_period = 300

  target_group_arns = [
    aws_lb_target_group.frontend_tg.arn,
    aws_lb_target_group.gateway_tg.arn
  ]

  launch_template {
    id      = aws_launch_template.ecommerce_nodes.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }
}
