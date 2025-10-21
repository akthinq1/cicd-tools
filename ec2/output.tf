output "jenkins-ec2-ip" {
  value = aws_instance.jenkins.public_ip
}

output "jenkin-agent-ec2-ip" {
  value = aws_instance.jenkins-agent.public_ip
}

output "jenkins-r53" {
  value = aws_route53_record.jenkins.name
}