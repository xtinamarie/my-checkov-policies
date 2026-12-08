# Fails: EC2 instance with static SSH key pair attached
resource "aws_instance" "fail_static_key" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
  key_name      = "legacy-prod-bastion-key"
}

# Fails: launch template attaching static SSH key pair to ASG/EKS nodes
resource "aws_launch_template" "fail_lt_static_key" {
  name_prefix   = "noncompliant-lt-key-"
  image_id      = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
  key_name      = "eks-worker-ssh-key"
}
