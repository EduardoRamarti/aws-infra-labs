data "aws_route_table" "private_rt" {
  filter {
    name   = "route-table-id"
    values = ["rtb-06f7d4fb27f11e611"]
  }
}