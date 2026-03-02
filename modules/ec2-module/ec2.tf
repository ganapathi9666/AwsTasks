resource "aws_instance" "Aruna" {
  ami                         = var.ami
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.sg_id]
  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install nginx -y
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>${var.instance_name}</h1>" > /var/www/html/index.html

              EOF

  tags = {
    Name = var.instance_name
  }
}
