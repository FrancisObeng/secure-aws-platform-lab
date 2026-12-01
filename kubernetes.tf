# --- Kubernetes lab server (k3s) ---
# Off by default. Turn it on with enable_k8s = true in terraform.tfvars.
# One server running k3s, a small certified Kubernetes. Same rules as the web
# server: no SSH and no Kubernetes API port open. You manage it through SSM.

resource "aws_security_group" "k8s" {
  count       = var.enable_k8s ? 1 : 0
  name        = "${var.project_name}-k8s-sg"
  description = "k3s server - no SSH, no API port; HTTP from my IP only; outbound HTTPS only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP to the Kubernetes ingress (Traefik), from my IP only"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "HTTPS out for SSM, package updates, k3s install, and container images"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-k8s-sg" }
}

resource "aws_instance" "k8s" {
  #checkov:skip=CKV_AWS_88:Public IP needed for SSM and image pulls without NAT or VPC endpoints ($30+/mo); no SSH, no API port, HTTP from one IP only
  count                       = var.enable_k8s ? 1 : 0
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.k8s_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.k8s[0].id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm.name
  associate_public_ip_address = true
  monitoring                  = true
  ebs_optimized               = true

  # IMDSv2 required, same as the web server
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Bigger encrypted disk: container images take space
  root_block_device {
    encrypted   = true
    volume_size = 20
    volume_type = "gp3"
  }

  # Runs once at first boot: patch the OS, then install k3s.
  # --secrets-encryption: Kubernetes Secrets are encrypted on disk.
  # The k3s SELinux package isn't published for Amazon Linux, so we skip it.
  user_data_replace_on_change = true
  user_data                   = <<-EOT
    #!/bin/bash
    set -euxo pipefail
    dnf -y update
    curl -sfL https://get.k3s.io | INSTALL_K3S_SKIP_SELINUX_RPM=true INSTALL_K3S_EXEC="--secrets-encryption" sh -
  EOT

  tags = { Name = "${var.project_name}-k8s" }
}
