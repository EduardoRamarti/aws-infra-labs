data "aws_security_group" "endpoints_sg" {
  id = var.security_group_ep
}
data "aws_security_group" "db_sg" {
  id = var.security_group_db
}
data "aws_security_group" "db_proxy_sg" {
  id = var.security_group_db_proxy
}