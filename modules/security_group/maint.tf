resource "aws_security_group" "web_sg" {
  name        = "WebSG0403"
  description = "Allow HTTP from internet"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "WebSG0403"
  }
}
resource "aws_security_group" "private_sg" {
  name        = "pvtSG0403"
  description = "Allow Node.js traffic from WebSG"
  vpc_id      = var.vpc_id

  ingress {
    description     = "NodeJS App Port"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "pvtSG0403"
  }
}
