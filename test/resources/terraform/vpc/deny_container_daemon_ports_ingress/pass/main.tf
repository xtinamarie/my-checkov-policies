# Passes: public HTTPS on 443 does not overlap container control-plane ports
resource "aws_vpc_security_group_ingress_rule" "pass_public_https" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Passes: Docker daemon port 2376 restricted to internal RFC1918 CIDR
resource "aws_vpc_security_group_ingress_rule" "pass_private_docker_tls" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "10.0.0.0/8"
  from_port         = 2376
  to_port           = 2376
  ip_protocol       = "tcp"
}

# Passes: Kubelet ingress from another security group rather than 0.0.0.0/0
resource "aws_security_group_rule" "pass_source_sg_kubelet" {
  security_group_id        = "sg-0123456789abcdef0"
  type                     = "ingress"
  source_security_group_id = "sg-fedcba9876543210f"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
}

# Passes: egress rule is ignored even on sensitive ports
resource "aws_security_group_rule" "pass_egress_rule" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "egress"
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 6443
  to_port           = 6443
  protocol          = "tcp"
}

# Passes: boundary test confirming /8 CIDR is accepted while /0 through /7 are rejected
resource "aws_vpc_security_group_ingress_rule" "pass_boundary_slash_8" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "10.0.0.0/8"
  from_port         = 6443
  to_port           = 6443
  ip_protocol       = "tcp"
}

# Passes: modern SG ingress rule referencing another security group with no public CIDR
resource "aws_vpc_security_group_ingress_rule" "pass_v2_referenced_sg" {
  security_group_id            = "sg-0123456789abcdef0"
  referenced_security_group_id = "sg-fedcba9876543210f"
  from_port                    = 10250
  to_port                      = 10250
  ip_protocol                  = "tcp"
}

# Passes: all-protocol (-1) ingress rule restricted to private RFC1918 /8 CIDR
resource "aws_vpc_security_group_ingress_rule" "pass_v2_all_protocols_private" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "10.0.0.0/8"
  ip_protocol       = "-1"
}
