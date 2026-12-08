variable "hop_limit" {
  type        = number
  description = "IMDS hop limit without default to test unresolved variable behavior"
}

resource "aws_instance" "unresolved_var_instance" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = var.hop_limit
  }
}
