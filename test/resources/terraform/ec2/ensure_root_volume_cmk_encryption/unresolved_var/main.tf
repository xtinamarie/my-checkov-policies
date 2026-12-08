variable "root_kms_key_id" {
  type        = string
  description = "KMS key ARN without default to test unresolved variable behavior"
}

resource "aws_instance" "unresolved_var_instance" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  root_block_device {
    encrypted  = true
    kms_key_id = var.root_kms_key_id
  }
}
