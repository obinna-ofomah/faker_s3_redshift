resource "aws_security_group" "redshift_sg" {
  name        = "Redshift_SG"
  description = "Allow All Traffics"
  vpc_id      = aws_vpc.redshift_vpc.id

  tags = {
    Name = "allow_tls"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_inbound" {
  security_group_id = aws_security_group.redshift_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 5439
  ip_protocol       = "tcp"
  to_port           = 5439
}

