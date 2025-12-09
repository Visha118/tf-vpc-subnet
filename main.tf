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

  tags = {
    Name = "tf-vpc-subnet"
  }

}

# create a security group
# why create a security group?

# create a ec2 instance
# why create ec2 instance?
resource "aws_instance" "main" {
  ami           = "ami-068c0051b15cdb816"
  instance_type = "t2.micro" #what is t2.micro meaning? #Hardware configuration - 1 vCPU, 1 GiB Memory

  subnet_id = aws_subnet.main.id
  # security_groups = [] # security group not created yet

  tags = {
    Name = "tf-vpc-subnet"
  }

}

# create rsa private key resource
# why create rsa private key resource?