# tf-vpc-subnet
This is a practice repo for implementing vpc and subnet

simple project ver 0 - create a public ec2 instance and connect to it via SSH.
1. create a public ec2 instance
create vpc, subnet, ec2
2. connect to ec2 instance via ssh
create private key rsa authentication.

project ver 1 - implementing bastion host. (way to ssh private subnet - ec2 instance from internet)
public ec2 instance (public subnet)
private ec2 instance (private subnet)

From internet, I want to connect to private ec2 instance.
How to do it?
1. using ssh, connect to public ec2 instance.
2. from this terminal of public ec2 instance, use ssh to connect to ec2 private instance.

At each step, ask why?
It is fine to take chatgpt help, important thing is to develop understanding and practice in - aws resource and terraform code.

