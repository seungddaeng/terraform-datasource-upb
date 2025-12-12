output "ec2_public_ip" {
  description = "IP pública de la instancia EC2"
  value       = aws_instance.web.public_ip
}

output "ec2_url" {
  description = "URL HTTP para probar el servidor web"
  value       = "http://${aws_instance.web.public_ip}"
}
