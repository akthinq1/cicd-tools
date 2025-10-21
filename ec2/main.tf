resource "aws_instance" "jenkins" {
  ami                    = var.ami_id
  instance_type          = "t3.medium"
  vpc_security_group_ids = [aws_security_group.jenkins-sg.id]
  tags = merge(
    local.common_tags,
    {
      name="${var.project}-${var.environment}-jenkins"
    }
  )

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
  }

  user_data = file("jenkins.sh")
}


resource "aws_instance" "jenkins-agent" {
  ami                    = var.ami_id
  instance_type          = "t3.small"
  vpc_security_group_ids = [aws_security_group.jenkins-sg.id]
  tags = merge(
    local.common_tags,
    {
      name="${var.project}-${var.environment}-jenkins"
    }
  )

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
  }

  user_data = file("jenkins-agent.sh")
}

resource "aws_security_group" "jenkins-sg" {
  name        = "allow=all"
  description = "allow-all- traffic"

  ingress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

   tags = merge(
    local.common_tags,
    {
      name="${var.project}-${var.environment}-jenkins"
    }
   )
}

resource "aws_route53_record" "jenkins" {
  zone_id = var.zone_id
  name ="jenkins.${var.zone_name}"
  type="A"
  ttl=1
  records = [aws_instance.jenkins.public_ip]
  allow_overwrite = true
}

resource "aws_route53_record" "jenkin-agent" {
  zone_id = var.zone_id
  name ="jenkins-agent.${var.zone_name}"
  type="A"
  ttl=1
  records = [aws_instance.jenkins-agent.public_ip]
  allow_overwrite = true
}
