output "id" {
  value       = "${join("", aws_elasticache_replication_group.sym-redis.*.id)}"
  description = "Redis cluster id"
}

output "endpoint" {
  value       = "${join("", aws_elasticache_replication_group.sym-redis.*.primary_endpoint_address)}"
  description = "Redis Enpoint URL"
}

output "security_group_id" {
  value       = "${join("", aws_security_group.sym-redis.*.id)}"
  description = "Security group id"
}

output "port" {
  value       = "${var.port}"
  description = "Redis port"
}

output "host" {
  value       = "${module.dns.hostname}"
  description = "Redis host"
}
