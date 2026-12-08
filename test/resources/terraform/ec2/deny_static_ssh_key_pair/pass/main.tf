# Passes: EC2 instance managed via SSM Session Manager with no static SSH key pair
resource "aws_instance" "pass_ssm_no_key" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}

# Passes: explicit empty key_name
resource "aws_instance" "pass_empty_key" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
  key_name      = ""
}

# Passes: launch template without static SSH key pair
resource "aws_launch_template" "pass_lt_no_key" {
  name_prefix   = "compliant-lt-nokey-"
  image_id      = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}
