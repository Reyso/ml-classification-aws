# =====================================================
# S3 BUCKET
# =====================================================

resource "aws_s3_bucket" "bucket_flask" {
  bucket = var.bucket_name

  tags = {
    Name        = "ml-artifacts"
    Environment = "Lab4"
  }

  # Envia a aplicação para o S3
  provisioner "local-exec" {
    command = "bash '${path.module}/upload_to_s3.sh' '${self.bucket}'"
  }

  # Remove os objetos antes de destruir o bucket
  provisioner "local-exec" {
    when    = destroy
    command = "aws s3 rm s3://${self.bucket}/ --recursive"
  }
}



# =====================================================
# EC2 CONFIGURATION
# =====================================================

locals {
  instance_count = var.high_availability ? var.n_instance : 1
}



# =====================================================
# SECURITY GROUP
# =====================================================

resource "aws_security_group" "ml_api_sg" {
  name        = "ml_api_sg"
  description = "Security group for Flask application"

  ingress {
    description = "Application access from configured network"
    from_port = 5000
    to_port = 5000
    protocol = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  egress {
    description = "Outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ml_api_sg"
  }
}


# =====================================================
# IAM ROLE
# =====================================================

resource "aws_iam_role" "ec2_s3_access_role" {
  name = "ec2_s3_access_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "ec2_s3_access_role"
  }
}


# =====================================================
# IAM INLINE POLICY
# =====================================================

resource "aws_iam_role_policy" "s3_access_policy" {
  name = "s3_access_policy"

  role = aws_iam_role.ec2_s3_access_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]

        Effect = "Allow"

        Resource = [
          aws_s3_bucket.bucket_flask.arn,
          "${aws_s3_bucket.bucket_flask.arn}/*"
        ]
      }
    ]
  })
}


# =====================================================
# IAM INSTANCE PROFILE
# =====================================================

resource "aws_iam_instance_profile" "ec2_s3_profile" {
  name = "ec2_s3_profile"

  role = aws_iam_role.ec2_s3_access_role.name
}


# =====================================================
# EC2 INSTANCES
# =====================================================

resource "aws_instance" "server_ml_api" {
  count = local.instance_count

  ami           = var.ami_id
  instance_type = var.instance_type

  iam_instance_profile = aws_iam_instance_profile.ec2_s3_profile.name

  vpc_security_group_ids = [
    aws_security_group.ml_api_sg.id
  ]

  # Garante que a permissão S3 esteja associada à role
  # antes da criação da instância.
  depends_on = [
    aws_iam_role_policy.s3_access_policy
  ]

  # Inicialização da aplicação
  user_data = <<-EOF
    #!/bin/bash

    yum update -y

    yum install -y python3 python3-pip awscli

    mkdir -p /ml_app

    aws s3 sync s3://${var.bucket_name}/ /ml_app/

    pip3 install -r /ml_app/requirements.txt

    cd /ml_app

    nohup gunicorn -w 4 -b 0.0.0.0:5000 app:app > /var/log/gunicorn.log 2>&1 &
  EOF

  tags = {
    Name = "Deploy-${count.index + 1}-Flask"
  }
}
