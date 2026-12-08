variable "ssh_key_name" {
  type        = string
  description = "SSH key name without default to test unresolved variable behavior"
}

resource "aws_instance" "unresolved_var_instance" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
  key_name      = var.ssh_key_name
}
