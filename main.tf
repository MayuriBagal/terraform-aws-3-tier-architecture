# define remote backend
terraform {
  backend "s3" {
    bucket = "class-practice-terraform-backend-bucket"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}

# define provider
provider "aws" {
  region = "us-east-2"
}

# define vpc
resource "aws_vpc" "tf-vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# define private subnet
resource "aws_subnet" "tf-private-subnet" {
  vpc_id            = aws_vpc.tf-vpc.id
  cidr_block        = var.private_sub_cidr
  availability_zone = var.az2
  tags = {
    Name = "${var.project_name}-private-subnet"
  }
}

#define public subnet
resource "aws_subnet" "tf-public-subnet" {
  vpc_id                  = aws_vpc.tf-vpc.id
  cidr_block              = var.public_sub_cidr
  availability_zone       = var.az2
  map_public_ip_on_launch = true #auto assign ip = enable
  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

#define internet gateway
resource "aws_internet_gateway" "tf-IGW" {
  vpc_id = aws_vpc.tf-vpc.id
  tags = {
    Name = "${var.project_name}-IGW"
  }
}

#use existing route table which is created by vpc
resource "aws_default_route_table" "tf-main-RT" {
  default_route_table_id = aws_vpc.tf-vpc.default_route_table_id
  tags = {
    Name = "${var.project_name}-main-RT"
  }
}

#define routes in main route table
resource "aws_route" "tf-route" {
  route_table_id         = aws_vpc.tf-vpc.default_route_table_id
  destination_cidr_block = var.IGW_cidr
  gateway_id             = aws_internet_gateway.tf-IGW.id
}

#define security group
resource "aws_security_group" "tf-SG" {
  vpc_id = aws_vpc.tf-vpc.id
  name   = "${var.project_name}-SG"
  #incoming rule
  ingress {
    description = "allow ssh"
    to_port     = 22
    from_port   = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "allow http"
    to_port     = 80
    from_port   = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "allow mysql"
    to_port     = 3306
    from_port   = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  #define outgoing traffic
  egress {
    description = "allow all"
    to_port     = 0
    from_port   = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

  depends_on = [aws_vpc.tf-vpc]
}

# define app server in private subnet
resource "aws_instance" "tf-app-server" {
  subnet_id              = aws_subnet.tf-private-subnet.id
  availability_zone      = var.az2
  ami                    = var.ami
  key_name               = var.key
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.tf-SG.id]
  tags = {
    Name = "${var.project_name}-app-server"
  }

  depends_on = [aws_security_group.tf-SG]
}

#define web server in public subnet
resource "aws_instance" "tf-web-server" {
  subnet_id              = aws_subnet.tf-public-subnet.id
  availability_zone      = var.az2
  ami                    = var.ami
  key_name               = var.key
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.tf-SG.id]
  tags = {
    Name = "${var.project_name}-web-server"
  }
  depends_on = [aws_security_group.tf-SG]
}

# Define private DB subnet
resource "aws_subnet" "tf-db-private-subnet" {
  vpc_id            = aws_vpc.tf-vpc.id
  cidr_block        = var.db_sub_cidr
  availability_zone = var.az2

  tags = {
    Name = "${var.project_name}-db-private-subnet"
  }
}

# Elastic IP for NAT Gateway
resource "aws_eip" "tf-nat-eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nat-eip"
  }
}

# NAT Gateway
resource "aws_nat_gateway" "tf-nat-gateway" {
  allocation_id = aws_eip.tf-nat-eip.id
  subnet_id     = aws_subnet.tf-public-subnet.id

  tags = {
    Name = "${var.project_name}-nat-gateway"
  }

  depends_on = [
    aws_internet_gateway.tf-IGW
  ]
}

# Private route table
resource "aws_route_table" "tf-private-RT" {
  vpc_id = aws_vpc.tf-vpc.id

  tags = {
    Name = "${var.project_name}-private-RT"
  }
}

# Route private traffic through NAT Gateway
resource "aws_route" "tf-private-route" {
  route_table_id         = aws_route_table.tf-private-RT.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.tf-nat-gateway.id
}

# Associate private app subnet with private route table
resource "aws_route_table_association" "tf-private-app-association" {
  subnet_id      = aws_subnet.tf-private-subnet.id
  route_table_id = aws_route_table.tf-private-RT.id
}

