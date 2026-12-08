resource "aws_instance" "module_instance" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"
}
