variable "demo_igw_name" {
    description = "IGW NAME"
    default = "demo_igw"
}

variable "public_subnet_cidrs" {
    description = "CIDR Block"
    default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "availability_zones" {
    description = "AZ"
    default = ["us-east-1a", "us-east-1b"]
}

variable "private_subnet_cidrs" {
    description = "CIDR Block"
    default = ["10.0.3.0/24", "10.0.4.0/24"]
}