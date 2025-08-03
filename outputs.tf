output "vpc_id" {
    value = aws_vpc.demo_vpc.id
}
output "igw_id" {
    value = aws_internet_gateway.demo_igw.id
}