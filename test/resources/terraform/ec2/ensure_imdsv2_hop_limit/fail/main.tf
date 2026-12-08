# Fails: missing metadata_options block on aws_instance
resource "aws_instance" "fail_missing_metadata_options" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}

# Fails: IMDSv2 enabled but hop limit > 1 (allows containers behind local bridge to reach IMDS)
resource "aws_instance" "fail_hop_limit_2" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
}

# Fails: hop limit is 1 but http_tokens is optional (allows IMDSv1)
resource "aws_instance" "fail_imdsv1_optional" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "optional"
    http_put_response_hop_limit = 1
  }
}

# Fails: launch template omitting metadata_options (catches gap where CKV_AWS_341 passes omitted blocks)
resource "aws_launch_template" "fail_lt_missing_metadata" {
  name_prefix   = "noncompliant-lt-missing-"
  image_id      = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}

# Fails: launch template with hop limit = 2
resource "aws_launch_template" "fail_lt_hop_limit_2" {
  name_prefix   = "noncompliant-lt-hop2-"
  image_id      = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
}
