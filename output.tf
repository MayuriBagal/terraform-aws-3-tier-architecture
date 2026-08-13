#print public ip on terminal
output "vpc_id" {
  value = aws_vpc.tf-vpc.id
}

output "public_ip" {
  value = aws_instance.tf-web-server.public_ip
}

output "private_ip" {
  value = aws_instance.tf-web-server.private_ip
}

