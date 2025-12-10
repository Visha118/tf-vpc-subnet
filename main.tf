# simple project ver 0 - create a public ec2 instance and connect to it via SSH.
# once this project is done, give chatgpt the requirement and ask it to build the project and see what different it do.
# discussion is in progress from this chatgpt link - https://chatgpt.com/c/69387015-5e00-8321-af05-6efff9a443ff (chrome)

# create a vpc
# why create a vpc? - to create my own personal boundary/my own private network in aws network.
# The resources that will be created within this boundary/private network - will be isolated from the other customers using aws. 
# By creating vpc, I can setup rules on how to let the traffic flow within my private network - vpc.
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16" # starting ip 10.0.0.1 and ending ip 10.0.255.254

  tags = {
    Name = "tf-vpc-subnet"
  }
}


# create a public subnet
# why create subnet? - A VPC is only a big network boundary. Subnets(network segmentation) divide it into smaller zones where resources actually live and get controlled access.
# creating multiple subnets in vpc - allows use to use each subnet for a different purpose and with different rules regarding traffic movement.
# Example - ec2 instance hosting public website will be placed in public subnet, the website database will be placed in private subnet. 
#Achieving this function of public and private segmentation both in a vpc without subnet is not possible.

resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.0.0/24"

  map_public_ip_on_launch = true

  tags = {
    Name = "tf-vpc-subnet"
  }

}

# To make a subnet public -
# it's route table needs to have an route to Internet Gateway ( 0.0.0.0/0 -> internet gateway)
# and the route table needs to have an association with subnet. (subnet association)

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "tf-vpc-subnet"
  }
}

# for this route table, build an association with the subnet. This will enable us to make the subnet public.
resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.main.id

}

# create internet gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "tf-vpc-subnet"
  }

}

# create a security group
# why create a security group? -- because using default security group, I am not able to connect to ec2 instance.
# reason - the default security group inbound rule only allows the traffic from the resources that are using the same default security group, NOT from the internet/public ip from the internet.
resource "aws_security_group" "main" {
  name        = "tf-vpc-subnet-sg"
  description = "Allow SSH access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from any public IP"
    from_port   = 22
    to_port     = 22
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
    Name = "tf-vpc-subnet"
  }
}

# create a ec2 instance
# why create ec2 instance? -- it's a virtual server. 
# It is the place where I want to host the service and make the service available on network - privately or publicly.
resource "aws_instance" "main" {
  ami           = "ami-068c0051b15cdb816"
  instance_type = "t2.micro" #what is t2.micro meaning? #Hardware configuration - 1 vCPU, 1 GiB Memory

  subnet_id       = aws_subnet.main.id
  key_name        = aws_key_pair.main.key_name
  security_groups = [aws_security_group.main.id]

  tags = {
    Name = "tf-vpc-subnet"
  }

}

# create key pair resource
# why create key pair resource? -- To connect to ec2 instance via SSH, aws mandates having a key pair to be able to connect to ec2 instance securely.
resource "aws_key_pair" "main" {
  key_name   = "ec2-connect-key-pair"
  public_key = tls_private_key.main.public_key_openssh # to generate public key, we need to create resource - tls_private_key

  tags = {
    Name = "tf-vpc-subnet"
  }
}

resource "tls_private_key" "main" {
  algorithm = "RSA"
  rsa_bits  = 4096

}

# Save the private key locally (VERY IMPORTANT)
resource "local_file" "private_key" {
  filename        = "ec2-connect-private-key.pem"
  content         = tls_private_key.main.private_key_pem
  file_permission = "0400"

}