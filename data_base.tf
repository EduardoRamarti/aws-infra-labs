# Creating DB Subnet Group for Aurora 
resource "aws_db_subnet_group" "db_subnet_group" {
  name = "aws-masters-prod-ue1-db-subnet-group"
  subnet_ids = [
    data.aws_subnet.db1.id, data.aws_subnet.db2.id
  ]
  description = "DB subnets for Aurora"
  tags = {
    "Name"        = "aws-masters-prod-ue1-db-subnet-group",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating Aurora PostgreSQL Cluster
resource "aws_rds_cluster" "aurora_postgres_cluster" {
  cluster_identifier = "awsm-prod-aurora-pg"
  engine             = "aurora-postgresql"
  #engine_version = 
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name
  #availability_zones = [  ]
  database_name               = "aurora_postgresql_awsm"
  master_username             = "mikoshi"
  manage_master_user_password = true # avoid hardcode master's password
  vpc_security_group_ids      = [data.aws_security_group.db_sg.id]
  storage_encrypted           = true
  deletion_protection         = false
  serverlessv2_scaling_configuration {
    min_capacity = 0.5
    max_capacity = 2
  }
  skip_final_snapshot = true # avoiding final snapshots
  tags = {
    "Name"        = "awsm-prod-aurora-pg",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating Aurora PostgreSQL Instance
resource "aws_rds_cluster_instance" "aurora_postgres_cluster_instance" {
  identifier          = "awsm-prod-aurora-pg-instance-1"
  cluster_identifier  = aws_rds_cluster.aurora_postgres_cluster.id
  engine              = aws_rds_cluster.aurora_postgres_cluster.engine
  instance_class      = "db.serverless"
  publicly_accessible = false
  tags = {
    "Name"        = "awsm-prod-aurora-pg-instance-1",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

# Creating IAM Proxy Rol
resource "aws_iam_role" "rds_proxy_role" {
  name = "awsm-prod-rds-proxy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "rds.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name          = "awsm-prod-rds-proxy-role"
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

#Creating RDS Proxy Rol Policy
resource "aws_iam_role_policy" "rds_proxy_secret_policy" {
  name = "awsm-prod-rds-proxy-secret-policy"
  role = aws_iam_role.rds_proxy_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_rds_cluster.aurora_postgres_cluster.master_user_secret[0].secret_arn
      }
    ]
  })
}

# Creating RDS Proxy 
resource "aws_db_proxy" "db_proxy" {
  name                   = "awsm-prod-rds-proxy"
  engine_family          = "POSTGRESQL"
  idle_client_timeout    = 1800
  require_tls            = true
  role_arn               = aws_iam_role.rds_proxy_role.arn
  debug_logging          = false
  vpc_security_group_ids = [data.aws_security_group.db_proxy_sg.id]
  vpc_subnet_ids         = [data.aws_subnet.private1.id, data.aws_subnet.private2.id]
  auth {
    auth_scheme = "SECRETS"
    description = "Managed by Secrets Manager"
    iam_auth    = "DISABLED"
    secret_arn  = aws_rds_cluster.aurora_postgres_cluster.master_user_secret[0].secret_arn
  }
  tags = {
    "Name"        = "awsm_prod_rds_proxy",
    "Project"     = "aws-masters",
    "Environment" = "prod",
    "Owner"       = "mikoshi",
    "CostCenter"  = "mikoshi",
    "Region"      = "us-east-1",
    "ManageBy"    = "terraform"
  }
}

#Creating RDS Proxy target default group 
resource "aws_db_proxy_default_target_group" "db_proxy_default_tg" {
  db_proxy_name = aws_db_proxy.db_proxy.name
  connection_pool_config {
    max_connections_percent      = 50
    max_idle_connections_percent = 25
  }
  lifecycle {
    replace_triggered_by = [aws_db_proxy.db_proxy.id]
  }
}

#Creating RDS Proxy target
resource "aws_db_proxy_target" "db_proxy_tg" {
  db_proxy_name         = aws_db_proxy.db_proxy.name
  db_cluster_identifier = aws_rds_cluster.aurora_postgres_cluster.id
  target_group_name     = aws_db_proxy_default_target_group.db_proxy_default_tg.name
  lifecycle {
    replace_triggered_by = [aws_db_proxy.db_proxy.id]
  }
}


# Creating Secret for app_user
resource "random_password" "db_app_password" {
  length  = 24
  special = true
}

resource "aws_secretsmanager_secret" "db_app" {
  name = "awsm/prod/db-app"

  tags = {
    Name        = "awsm/prod/db-app"
    Project     = "aws-masters"
    Owner       = "mikoshi"
    CostCenter  = "mikoshi"
    Region      = "us-east-1"
    Environment = "prod"
    ManageBy    = "terraform"
  }
}

resource "aws_secretsmanager_secret_version" "db_app_v1" {
  secret_id = aws_secretsmanager_secret.db_app.id

  secret_string = jsonencode({
    username = "app_user"
    password = random_password.db_app_password.result
  })
}