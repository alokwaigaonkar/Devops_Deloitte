output "tools_public_ip" {
  value = aws_instance.host["tools"].public_ip
}

output "lab_public_ip" {
  value = aws_instance.host["lab"].public_ip
}

output "instance_ids" {
  value = { for k, v in aws_instance.host : k => v.id }
}

output "urls" {
  value = {
    jenkins     = "http://${aws_instance.host["tools"].public_ip}:8080"
    sonarqube   = "http://${aws_instance.host["tools"].public_ip}:9000"
    artifactory = "http://${aws_instance.host["tools"].public_ip}:8082"
    grafana     = "http://${aws_instance.host["lab"].public_ip}:3000"
  }
}

output "connect" {
  value = {
    tools = "aws ssm start-session --target ${aws_instance.host["tools"].id}"
    lab   = "aws ssm start-session --target ${aws_instance.host["lab"].id}"
  }
}

# Paste into ~/.ssh/config on your laptop for VS Code Remote-SSH (handbook Part 0.5).
# Public IPs change after stop/start: run terraform apply -refresh-only, then terraform output -raw ssh_config again.
output "ssh_config" {
  value = var.key_name == null ? "key_name is not set: connect with Session Manager (see the connect output)" : <<-EOT
    Host lab-${var.owner}-tools
      HostName ${aws_instance.host["tools"].public_ip}
      User ubuntu
      IdentityFile ~/.ssh/${var.key_name}.pem
    Host lab-${var.owner}-lab
      HostName ${aws_instance.host["lab"].public_ip}
      User ubuntu
      IdentityFile ~/.ssh/${var.key_name}.pem
  EOT
}
