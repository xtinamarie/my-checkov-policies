# Fails: unencrypted Docker daemon API exposed to 0.0.0.0/0
resource "aws_vpc_security_group_ingress_rule" "fail_docker_2375" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 2375
  to_port           = 2375
  ip_protocol       = "tcp"
}

# Fails: Kubernetes Kubelet API exposed over IPv6 ::/0
resource "aws_vpc_security_group_ingress_rule" "fail_ipv6_kubelet_10250" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv6         = "::/0"
  from_port         = 10250
  to_port           = 10250
  ip_protocol       = "tcp"
}

# Fails: broad port range overlapping Kubernetes API server 6443
resource "aws_vpc_security_group_ingress_rule" "fail_range_overlapping_6443" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 6000
  to_port           = 7000
  ip_protocol       = "tcp"
}

# Fails: etcd cluster ports 2379-2380 exposed to 0.0.0.0/0 via aws_security_group_rule
resource "aws_security_group_rule" "fail_sgr_etcd" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "ingress"
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 2379
  to_port           = 2380
  protocol          = "tcp"
}

# Fails: boundary test confirming /7 supernet is rejected (catches split-CIDR bypass)
resource "aws_vpc_security_group_ingress_rule" "fail_boundary_slash_7" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "128.0.0.0/7"
  from_port         = 2376
  to_port           = 2376
  ip_protocol       = "tcp"
}

# Fails: split-internet CIDR on aws_security_group_rule
resource "aws_security_group_rule" "fail_sgr_split_cidr" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "ingress"
  cidr_blocks       = ["0.0.0.0/1", "128.0.0.0/1"]
  from_port         = 6443
  to_port           = 6443
  protocol          = "tcp"
}

# Fails: protocol = "-1" (all traffic/ports) with from_port/to_port = 0 exposed to 0.0.0.0/0
resource "aws_security_group_rule" "fail_sgr_all_protocols" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "ingress"
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
}

# Fails: protocol = "all" (HCL alias for -1) with from_port/to_port = 0 exposed to 0.0.0.0/0
resource "aws_security_group_rule" "fail_sgr_protocol_all" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "ingress"
  cidr_blocks       = ["0.0.0.0/0"]
  from_port         = 0
  to_port           = 0
  protocol          = "all"
}

# Fails: modern SG ingress rule with ip_protocol = "-1" exposed to 0.0.0.0/0
resource "aws_vpc_security_group_ingress_rule" "fail_v2_all_protocols" {
  security_group_id = "sg-0123456789abcdef0"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  from_port         = -1
  to_port           = -1
}

# Fails: legacy SG rule allowing IPv6 ::/0 alongside private IPv4 CIDR on K8s API port 6443
resource "aws_security_group_rule" "fail_sgr_ipv6_public" {
  security_group_id = "sg-0123456789abcdef0"
  type              = "ingress"
  cidr_blocks       = ["10.0.0.0/8"]
  ipv6_cidr_blocks  = ["::/0"]
  from_port         = 6443
  to_port           = 6443
  protocol          = "tcp"
}
