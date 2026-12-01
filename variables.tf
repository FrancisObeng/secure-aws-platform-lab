variable "aws_region" {
  description = "AWS region to deploy into (free plan only allows us-east-2)"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "secure-lab"
}

variable "availability_zone" {
  description = "Availability zone for the subnets"
  type        = string
  default     = "us-east-2a"
}
variable "alert_email" {
  description = "Email address that receives CloudWatch alarm notifications"
  type        = string
}
variable "my_ip_cidr" {
  description = "Your public IP in CIDR form; the only address allowed to view the web page"
  type        = string
}

variable "enable_k8s" {
  description = "Build the single-node Kubernetes (k3s) lab server. Off by default to save credits."
  type        = bool
  default     = false
}

variable "k8s_instance_type" {
  description = "Size of the Kubernetes server. m7i-flex.large (2 vCPU, 8 GB) is the largest Free plan size."
  type        = string
  default     = "m7i-flex.large"
}
