#############################################
# Terraform Data Sources + EC2 en AWS
#############################################

# 1. Obtener la VPC existente por nombre (tag Name = "main-vpc")
data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = ["main-vpc"]
  }
}

# 2. Obtener las subnets de esa VPC
data "aws_subnets" "selected" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}

# 3. Obtener el último AMI Amazon Linux 2023 (x86_64)
data "aws_ami" "amazon_linux" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-*-x86_64"]
  }

  owners = ["amazon"]
}

# 4. Security Group para permitir HTTP (80) desde internet
resource "aws_security_group" "web_sg" {
  name        = "tf-datasource-web-sg"
  description = "Allow HTTP inbound traffic"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tf-datasource-web-sg"
  }
}

# 5. Crear EC2 usando los data sources
resource "aws_instance" "web" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t2.micro"
  subnet_id                   = data.aws_subnets.selected.ids[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web_sg.id]

  user_data = <<EOF
#!/bin/bash
yum update -y
yum install -y httpd
echo "Hola Mundo desde Terraform con Data Sources" > /var/www/html/index.html
systemctl enable httpd
systemctl start httpd
EOF

  tags = {
    Name        = "web-datasource"
    Environment = var.environment
  }
}
