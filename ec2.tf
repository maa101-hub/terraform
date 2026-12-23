resource "aws_key_pair" "deployer" {
       key_name="terra-key-ec2"
       public_key=file("terra-key-ec2.pub")
}
# VPC & Security Group
resource aws_default_vpc "default" {
  tags = {
    Name = "Default VPC"
  }
}

resource "aws_security_group" "my-security_group" {
  name        = "automate-sg"
  description = "this will add a TF genarated security group"
  vpc_id      = aws_default_vpc.default.id # interpolation
  # inbound rule : ingress
  # outobund rule : egress
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  ingress{
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks=["0.0.0.0/0"]
  }
    egress {
         description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}
# ec2 instance
resource "aws_instance" "my_instance"{
  key_name=aws_key_pair.deployer.key_name
  security_groups=[aws_security_group.my-security_group.name]
  instance_type=var.aws_instance_type
  region=var.aws_region
  ami=var.aws_ami
  user_data=file("install_nginx.sh")

  root_block_device {
    volume_size = var.aws_root_storage_size
    volume_type = "gp3"
  }
  tags={
    name="Terraform-EC2"
  }
}