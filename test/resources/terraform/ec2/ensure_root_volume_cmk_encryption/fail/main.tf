# Fails: missing root_block_device block (defaults to unencrypted or account default without explicit CMK)
resource "aws_instance" "fail_missing_root_block" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}

# Fails: encrypted = true using AWS-managed aws/ebs key instead of customer managed KMS key
resource "aws_instance" "fail_aws_managed_key" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  root_block_device {
    encrypted = true
  }
}

# Fails: explicitly unencrypted root volume
resource "aws_instance" "fail_unencrypted" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  root_block_device {
    encrypted = false
  }
}

# Fails: encrypted = true with empty kms_key_id
resource "aws_instance" "fail_empty_key" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  root_block_device {
    encrypted  = true
    kms_key_id = ""
  }
}

# Fails: uses AWS-managed alias/aws/ebs key instead of a customer managed KMS key
resource "aws_instance" "fail_aws_managed_alias" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  root_block_device {
    encrypted  = true
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:alias/aws/ebs"
  }
}
