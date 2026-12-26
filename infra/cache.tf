# Redis subnet group
resource "aws_elasticache_subnet_group" "main" {
  name       = "${local.resource_prefix}-redis-subnets"
  subnet_ids = aws_subnet.private[*].id
}

# Redis cluster
resource "aws_elasticache_cluster" "main" {
  cluster_id           = "${local.resource_prefix}-redis"
  engine               = "redis"
  engine_version       = "7.1"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"

  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [aws_security_group.redis.id]

  port = 6379
}
