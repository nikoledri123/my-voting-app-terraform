# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${local.resource_prefix}-cluster"

  tags = {
    Name = "${local.resource_prefix}-cluster"
  }
}
# Vote Service
module "vote" {
  source = "./modules/service"

  environment_name = var.env
  service_name     = "vote"

  image = "${data.aws_ecr_repository.vote.repository_url}:${var.image_tag}"

  cluster_arn        = aws_ecs_cluster.main.arn
  execution_role_arn = aws_iam_role.ecs_execution.arn

  subnet_ids         = aws_subnet.public[*].id
  security_group_ids = [aws_security_group.ecs.id]

  desired_count    = var.env == "prod" ? 2 : 1
  container_port   = 80
  target_group_arn = aws_lb_target_group.vote.arn

  environment = {
    REDIS_HOST = aws_elasticache_cluster.main.cache_nodes[0].address
    REDIS_PORT = "6379"
    OPTION_A   = var.option_a
    OPTION_B   = var.option_b
  }
}
# Result Service
module "result" {
  source = "./modules/service"

  environment_name = var.env
  service_name     = "result"

  image = "${data.aws_ecr_repository.result.repository_url}:${var.image_tag}"

  cluster_arn        = aws_ecs_cluster.main.arn
  execution_role_arn = aws_iam_role.ecs_execution.arn

  subnet_ids         = aws_subnet.public[*].id
  security_group_ids = [aws_security_group.ecs.id]

  desired_count    = var.env == "prod" ? 2 : 1
  container_port   = 80
  target_group_arn = aws_lb_target_group.result.arn

  environment = {
    DB_HOST = aws_db_instance.main.address
    DB_PORT = "5432"
    DB_USER = "voteadmin"
    DB_NAME = "votes"
    DB_SSL  = "true"
  }

  secrets = {
    DB_PASSWORD = aws_secretsmanager_secret.db.arn
  }
}
# Worker Service
module "worker" {
  source = "./modules/service"

  environment_name = var.env
  service_name     = "worker"

  image = "${data.aws_ecr_repository.worker.repository_url}:${var.image_tag}"

  cluster_arn        = aws_ecs_cluster.main.arn
  execution_role_arn = aws_iam_role.ecs_execution.arn

  subnet_ids         = aws_subnet.public[*].id
  security_group_ids = [aws_security_group.ecs.id]

  desired_count = var.env == "prod" ? 2 : 1

  environment = {
    REDIS_HOST = aws_elasticache_cluster.main.cache_nodes[0].address
    REDIS_PORT = "6379"
    DB_HOST    = aws_db_instance.main.address
    DB_PORT    = "5432"
    DB_USER    = "voteadmin"
    DB_NAME    = "votes"
    DB_SSL     = "true"
  }

  secrets = {
    DB_PASSWORD = aws_secretsmanager_secret.db.arn
  }
}
