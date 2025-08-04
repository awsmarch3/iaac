resource "aws_vpc" "demo_vpc" {
    cidr_block = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support = true
}

resource "aws_internet_gateway" "demo_igw" {
    vpc_id = aws_vpc.demo_vpc.id
    depends_on = [
        aws_vpc.demo_vpc
    ]
    tags = {
        Name = var.demo_igw_name
    }
}



#Subnet configuration

resource "aws_subnet" "demo_pub_sub" {
  count = length(var.public_subnet_cidrs)
  vpc_id     = aws_vpc.demo_vpc.id
  depends_on = [
    aws_vpc.demo_vpc
  ]
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "demo-pub-subnet-${count.index +1 }"
  }
}


resource "aws_subnet" "demo_pvt_sub" {
  count = length(var.private_subnet_cidrs)
  vpc_id     = aws_vpc.demo_vpc.id
  depends_on = [
    aws_vpc.demo_vpc
  ]
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "demo-pvt-subnet-${count.index +1 }"
  }
}





#Elastic IP for NAT aws_internet_gateway

resource "aws_eip" "eip_nat" {
  depends_on = [aws_internet_gateway.demo_igw]
  domain = "vpc"

}



#NAT gateway 


resource "aws_nat_gateway" "public_nat" {
  #count = length(var.public_subnet_cidrs)
  allocation_id = aws_eip.eip_nat.id
  subnet_id     = aws_subnet.demo_pub_sub[0].id

  tags = {
    Name = "demo-NAT"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.demo_igw]
}


#Public Route Table
resource "aws_route_table" "pub_rt" {
  vpc_id = aws_vpc.demo_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo_igw.id
  }


  tags = {
    Name = "demo-public-route-table"
  }
}


#Private Route table

resource "aws_route_table" "pvt_rt" {
  vpc_id = aws_vpc.demo_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.public_nat.id
  }


  tags = {
    Name = "demo-private-route-table"
  }
}


################################Route-table Associations#################


resource "aws_route_table_association" "demo_public_rt_asociation" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.demo_pub_sub[count.index].id
  route_table_id = aws_route_table.pub_rt.id
  depends_on = [aws_route_table.pub_rt]
}


resource "aws_route_table_association" "demo_pvt_rt_asociation" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.demo_pvt_sub[count.index].id
  route_table_id = aws_route_table.pub_rt.id
  depends_on = [aws_route_table.pvt_rt]
}


