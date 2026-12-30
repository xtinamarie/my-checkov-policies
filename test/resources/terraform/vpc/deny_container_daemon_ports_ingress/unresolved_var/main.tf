variable "allowed_cidr" {
  type        = string
  description = "Ingress CIDR without default to test unresolved variable behavior"
}

resource "aws_vpc_security_group_ingress_rule" "unresolved_var_rule" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = var.allowed_cidr
  from_port         = 6443
  to_port           = 6443
  ip_protocol       = "tcp"
}
