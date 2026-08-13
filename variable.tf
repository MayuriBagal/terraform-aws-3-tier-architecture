# define and assign variable
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "private_sub_cidr" {
  default = "10.0.0.0/20"
}
variable "public_sub_cidr" {
  default = "10.0.16.0/20"
}

variable "az1" {
  default = "us-east-2b"
}

variable "az2" {
  default = "us-east-2a"
}

variable "project_name" {
  default = "TCS"
}

variable "IGW_cidr" {
  default = "0.0.0.0/0"
}

variable "ami" {
  default = "ami-048f644e868baa0e8"
}

variable "key" {
  default = "2-tier-key"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "db_sub_cidr" {
  default = "10.0.32.0/20"
}