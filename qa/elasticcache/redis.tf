resource "aws_security_group" "sym-redis" {
  count  = "${var.enabled == "true" ? 1 : 0}"
  vpc_id = "${var.vpc_id}"
  name   = "${var.namespace}-shared"

  ingress {
    from_port       = "${var.port}"              # Redis
    to_port         = "${var.port}"
    protocol        = "tcp"
    security_groups = ["${var.security_groups}"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = "${var.redis-tags}"
}

resource "aws_elasticache_subnet_group" "sym-redis" {
  count      = "${var.enabled == "true" ? 1 : 0}"
  name       = "${var.namespace}"
  subnet_ids = ["${var.subnets}"]
}

resource "aws_elasticache_parameter_group" "sym-redis" {
  count  = "${var.enabled == "true" ? 1 : 0}"
  name   = "${var.namespace}-${var.region}-cluster"
  family = "${var.family}"

  parameter {
    name  = "reserved-memory-percent"
    value = "25"
  }

  parameter {
    name  = "min-slaves-to-write"
    value = "1"
  }
}

resource "aws_elasticache_replication_group" "sym-redis" {
  count                         = "${var.enabled == "true" ? 1 : 0}"
  replication_group_id          = "${var.namespace}-${var.region}-cache"
  replication_group_description = "${var.namespace}-ms-cache-${var.region}"
  node_type                     = "${var.instance_type}"
  number_cache_clusters         = "${var.cluster_size}"
  port                          = "${var.port}"
  parameter_group_name          = "${aws_elasticache_parameter_group.sym-redis.name}"
  availability_zones            = ["${slice(var.availability_zones, 0, var.cluster_size)}"]
  automatic_failover_enabled    = "${var.automatic_failover}"
  subnet_group_name             = "${aws_elasticache_subnet_group.sym-redis.name}"
  security_group_ids            = ["${aws_security_group.sym-redis.id}"]
  maintenance_window            = "${var.maintenance_window}"
  notification_topic_arn        = "${var.notification_topic_arn}"
  engine_version                = "${var.engine_version}"
  at_rest_encryption_enabled    = "${var.at_rest_encryption_enabled}"
  transit_encryption_enabled    = "${var.transit_encryption_enabled}"
  auth_token                    = "${var.auth_token}"

  tags = "${var.redis-tags}"
}

module "dns" {
  source  = "./dns/"
  enabled = "${var.enabled}"
  name    = "${var.vanity_name}"
  ttl     = 60
  zone_id = "${var.zone_id}"
  records = ["${aws_elasticache_replication_group.sym-redis.*.primary_endpoint_address}"]
}
