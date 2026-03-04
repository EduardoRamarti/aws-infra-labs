# Allocating EIP
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    "Name"        = "nat_eip",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating NAT Gateway 
resource "aws_nat_gateway" "awsm_prod_ue1_natg" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = data.aws_subnet.public.id
  tags = {
    "Name"        = "awsm_prod_ue1_natg",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Adding Route to NAT G on private's RT
resource "aws_route" "private_natg_rt" {
  route_table_id         = data.aws_route_table.private_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.awsm_prod_ue1_natg.id
}

