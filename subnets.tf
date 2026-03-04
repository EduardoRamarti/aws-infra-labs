data "aws_subnet" "public" {
  id = var.public_subnet_1_id
}
data "aws_subnet" "private1" {
  id = var.private_subnet_1_id
}
data "aws_subnet" "private2" {
  id = var.private_subnet_2_id
}
data "aws_subnet" "db1" {
  id = var.db_subnet_1_id
}
data "aws_subnet" "db2" {
  id = var.db_subnet_2_id
}