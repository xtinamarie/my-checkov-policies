resource "aws_vpc_security_group_ingress_rule" "module_private_k8s_api" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 6443
  to_port           = 6443
  ip_protocol       = "tcp"
}
