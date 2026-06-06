//vpc
resource "aws_vpc" "rp-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
  tags = {
    Name = "rp-vpc"
  }

}

//public subnets 
resource "aws_subnet" "rp-public1" {
  availability_zone       = "us-east-1a"
  cidr_block              = "10.0.0.0/20"
  vpc_id                  = aws_vpc.rp-vpc.id
  map_public_ip_on_launch = true

  tags = {
    Name = "rp-public1"
  }
}

resource "aws_subnet" "rp-public2" {
  availability_zone       = "us-east-1b"
  cidr_block              = "10.0.16.0/20"
  vpc_id                  = aws_vpc.rp-vpc.id
  map_public_ip_on_launch = true

  tags = {
    Name = "rp-public2"
  }
}

//private subnets 
resource "aws_subnet" "rp-private1" {
  availability_zone = "us-east-1a"
  cidr_block        = "10.0.128.0/20"
  vpc_id            = aws_vpc.rp-vpc.id

  tags = {
    Name = "rp-private1"
  }
}

resource "aws_subnet" "rp-private2" {
  availability_zone = "us-east-1b"
  cidr_block        = "10.0.144.0/20"
  vpc_id            = aws_vpc.rp-vpc.id

  tags = {
    Name = "rp-private2"
  }
}

//internet gateway
resource "aws_internet_gateway" "rp-igw" {
  vpc_id = aws_vpc.rp-vpc.id

  tags = {
    Name = "rp-igw"
  }
}

//elastic ip and nat gateway
resource "aws_eip" "rp-nat-eip" {
  domain = "vpc"
  tags = {
    Name = "rp-nat-eip"
  }

}
resource "aws_nat_gateway" "rp-nat-gw" {
  allocation_id = aws_eip.rp-nat-eip.id
  subnet_id     = aws_subnet.rp-public1.id

  tags = {
    Name = "rp-nat-gw"
  }
}

//route tables
resource "aws_route_table" "rp-public-rt" {
  vpc_id = aws_vpc.rp-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.rp-igw.id
  }
  tags = {
    Name = "rp-public-rt"
  }
}

resource "aws_route_table" "rp-private-rt" {
  vpc_id = aws_vpc.rp-vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.rp-nat-gw.id
  }
  tags = {
    Name = "rp-private-rt"
  }
}

resource "aws_default_route_table" "rp-main-rt" {
  default_route_table_id = aws_vpc.rp-vpc.default_route_table_id
}

//public and private subnet association
resource "aws_route_table_association" "rp-rta1" {
  subnet_id      = aws_subnet.rp-private1.id
  route_table_id = aws_route_table.rp-private-rt.id
}

resource "aws_route_table_association" "rp-rta2" {
  subnet_id      = aws_subnet.rp-private2.id
  route_table_id = aws_route_table.rp-private-rt.id
}

resource "aws_route_table_association" "rp-rta3" {
  subnet_id      = aws_subnet.rp-public1.id
  route_table_id = aws_route_table.rp-public-rt.id
}

resource "aws_route_table_association" "rp-rta4" {
  subnet_id      = aws_subnet.rp-public2.id
  route_table_id = aws_route_table.rp-public-rt.id
}