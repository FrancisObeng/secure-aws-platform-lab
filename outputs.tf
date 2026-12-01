output "instance_id" {
  description = "EC2 instance ID (use this to connect with SSM)"
  value       = aws_instance.web.id
}

output "vpc_id" {
  value = aws_vpc.main.id
}
output "web_url" {
  description = "Open this in your browser to see the app"
  value       = "http://${aws_instance.web.public_ip}"
}

output "k8s_instance_id" {
  description = "Kubernetes server ID (connect with SSM)"
  value       = try(aws_instance.k8s[0].id, null)
}

output "k8s_url" {
  description = "Apps exposed through the Kubernetes ingress"
  value       = try("http://${aws_instance.k8s[0].public_ip}", null)
}
