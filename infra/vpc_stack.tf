resource "aws_vpc" "redshift_vpc" {
  cidr_block = "10.100.0.0/16"

  tags = {
    Name = "Redshift VPC"
  }
}

resource "aws_internet_gateway" "internet_gw" {
  vpc_id = aws_vpc.redshift_vpc.id

  tags = {
    Name = "internet_gw"
  }
}


# Create two subnets with different AZs -- The node clusters 3 subnets in multiple AZs
resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.redshift_vpc.id
  cidr_block        = "10.100.10.0/24"
  availability_zone = "eu-west-2a"

  tags = {
    Name = "Public Subnet 1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id            = aws_vpc.redshift_vpc.id
  cidr_block        = "10.100.20.0/24"
  availability_zone = "eu-west-2b"

  tags = {
    Name = "Public Subnet 2"
  }
}
resource "aws_subnet" "public_subnet_3" {
  vpc_id            = aws_vpc.redshift_vpc.id
  cidr_block        = "10.100.30.0/24"
  availability_zone = "eu-west-2c"

  tags = {
    Name = "Public Subnet 3"
  }
}

# Create the subnets Route Tables
resource "aws_route_table" "public_rt_a" {
  vpc_id = aws_vpc.redshift_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gw.id
  }
  route {
    cidr_block = "10.100.0.0/16"
    gateway_id = "local"
  }
}
resource "aws_route_table" "public_rt_b" {
  vpc_id = aws_vpc.redshift_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gw.id
  }
  route {
    cidr_block = "10.100.0.0/16"
    gateway_id = "local"
  }
}
resource "aws_route_table" "public_rt_c" {
  vpc_id = aws_vpc.redshift_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gw.id
  }
  route {
    cidr_block = "10.100.0.0/16"
    gateway_id = "local"
  }
}

resource "aws_route_table_association" "rt_a" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt_a.id
}
resource "aws_route_table_association" "rt_b" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt_b.id
}
resource "aws_route_table_association" "rt_c" {
  subnet_id      = aws_subnet.public_subnet_3.id
  route_table_id = aws_route_table.public_rt_c.id
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id, aws_subnet.public_subnet_3.id]

  tags = {
    environment = "Development"
  }
}
