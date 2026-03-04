
data "aws_vpc" "vpc" {
  id = var.vpc_id
}

# Creating S3 Gateway Endpoint 
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Gateway"
  service_name      = "com.amazonaws.us-east-1.s3"

  route_table_ids = [
    data.aws_route_table.private_rt.id
  ]

  tags = {
    "Name"        = "awsm-s3g-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}


# Creating ECR API Interface Endpoint 
resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Interface"
  service_name      = "com.amazonaws.us-east-1.ecr.api"

  subnet_ids = [
    data.aws_subnet.private1.id, data.aws_subnet.private2.id
  ]
  security_group_ids  = [data.aws_security_group.endpoints_sg.id]
  private_dns_enabled = true
  tags = {
    "Name"        = "awsm-ecri-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating ECR DKR Interface endpoint
resource "aws_vpc_endpoint" "ecr_dkr_interface" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Interface"
  service_name      = "com.amazonaws.us-east-1.ecr.dkr"

  subnet_ids = [
    data.aws_subnet.private1.id, data.aws_subnet.private2.id
  ]
  security_group_ids  = [data.aws_security_group.endpoints_sg.id]
  private_dns_enabled = true
  tags = {
    "Name"        = "awsm-dkri-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating CloudWatch logs interface endpoint 
resource "aws_vpc_endpoint" "cloudwatch_interface" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Interface"
  service_name      = "com.amazonaws.us-east-1.logs"
  subnet_ids = [
    data.aws_subnet.private1.id, data.aws_subnet.private2.id
  ]
  security_group_ids  = [data.aws_security_group.endpoints_sg.id]
  private_dns_enabled = true
  tags = {
    "Name"        = "awsm-cwi-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating Secrets Manager Interface endpoint
resource "aws_vpc_endpoint" "secrets_manager_interface" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Interface"
  service_name      = "com.amazonaws.us-east-1.secretsmanager"
  subnet_ids = [
    data.aws_subnet.private1.id, data.aws_subnet.private2.id
  ]
  security_group_ids  = [data.aws_security_group.endpoints_sg.id]
  private_dns_enabled = true
  tags = {
    "Name"        = "awsm-smi-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating STS Interface endpoint
resource "aws_vpc_endpoint" "sts_interface" {
  vpc_id            = data.aws_vpc.vpc.id
  vpc_endpoint_type = "Interface"
  service_name      = "com.amazonaws.us-east-1.sts"
  subnet_ids = [
    data.aws_subnet.private1.id, data.aws_subnet.private2.id
  ]
  security_group_ids  = [data.aws_security_group.endpoints_sg.id]
  private_dns_enabled = true
  tags = {
    "Name"        = "awsm-stsi-ep",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

