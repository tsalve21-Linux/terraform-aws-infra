data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "public_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = var.public_subnet_id

  vpc_security_group_ids = [
    var.web_sg_id
  ]

  iam_instance_profile = "SSM_S3_EC2"

user_data = <<-EOF
#!/bin/bash
yum update -y
yum install -y nginx

systemctl start nginx
systemctl enable nginx

cat <<EOT > /etc/nginx/conf.d/default.conf
server {
    listen 80;

    location / {
        proxy_pass http://10.0.2.230:3000;
    }
}
EOT

systemctl restart nginx
EOF

  tags = {
    Name = "${var.env}-WebServer"
  }
}

resource "aws_instance" "private_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = var.private_subnet_id

  vpc_security_group_ids = [
    var.private_sg_id
  ]

  iam_instance_profile = "SSM_S3_EC2"

  user_data = <<-EOF
#!/bin/bash
yum update -y
yum install -y nodejs

cat <<EOT > app.js
const http = require('http');
const port = 3000;

const server = http.createServer((req, res) => {
  res.end('Hello from Private EC2 🚀');
});

server.listen(port, () => {
  console.log(`Server running on port 3000`);
});
EOT

node app.js &
EOF

  tags = {
    Name = "${var.env}-PvtServer"
  }
}