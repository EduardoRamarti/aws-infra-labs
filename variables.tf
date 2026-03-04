# VPC
variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

# Subnets
variable "public_subnet_1_id" {
  description = "Public subnet ID where NAT Gateway will be deployed"
  type        = string
}
variable "private_subnet_1_id" {
  description = "Private subnet ID"
  type        = string
}
variable "private_subnet_2_id" {
  description = "Private subnet ID"
  type        = string
}
variable "db_subnet_1_id" {
  description = "Data Base's subnet id"
  type        = string
}
variable "db_subnet_2_id" {
  description = "Data Base's subnet id"
  type        = string
}

# Route Tables
variable "private_rt_id" {
  description = "Private RT ID Where NAT Gateway will be used"
  type        = string
}

# Security Groups
variable "security_group_ep" {
  description = "Security group for Endpoints"
  type        = string
}
variable "security_group_db" {
  description = "Security group for DB"
  type        = string
}
variable "security_group_db_proxy" {
  description = "Security group for DB proxy"
  type        = string
}