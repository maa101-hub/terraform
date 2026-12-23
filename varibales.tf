variable "aws_instance_type" {
  type=string
  default="m7i-flex.large"
}
variable "aws_region" {
  type=string
  default="us-east-1"
}
variable "aws_ami" {
  type=string
  default="ami-051e7e5ff9c53105f"
}
variable "aws_root_storage_size" {
  type=number
  default=8
}
