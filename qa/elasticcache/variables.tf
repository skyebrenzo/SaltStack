variable "enabled" {
  description = "Set to false to prevent from creating any resources"
  default     = "true"
}

variable "namespace" {
  default     = "sym-redis"
  description = "Namespace"
}

variable "auth_token" {
  default     = ""
  description = "shared secret for cluster access"
}

variable "name" {
  default     = "redis"
  description = "Name"
}

variable "aws_namespace" {
  default = {
    dev = "d.isym.io."
    qa  = "q.isym.io."
    uat = "uat.isym.io"
  }
}

variable "vanity_name" {
  default = "sym-ms-cache-cluster"
}

variable "region" {
  default     = "ause1"
  description = "deployment region within zone"
}

variable "security_groups" {
  type        = "list"
  default     = []
  description = "AWS security group ids"
}

variable "vpc_id" {
  default     = "REQUIRED"
  description = "AWS VPC id"
}

variable "subnets" {
  type        = "list"
  description = "AWS subnet ids"
  default     = []
}

variable "maintenance_window" {
  default     = "sat:07:00-sat:09:00"
  description = "Maintenance window"
}

variable "cluster_size" {
  default     = "3"
  description = "Count of nodes in cluster"
}

variable "port" {
  default     = "6379"
  description = "Redis port"
}

variable "instance_type" {
  default     = "cache.t2.micro"
  description = "Elastic cache instance type"
}

variable "family" {
  default     = "redis4.0"
  description = "Redis family "
}

variable "engine_version" {
  default     = "4.0.10"
  description = "Redis engine version"
}

variable "at_rest_encryption_enabled" {
  default     = "false"
  description = "Enable encryption at rest"
}

variable "transit_encryption_enabled" {
  default     = "true"
  description = "Enable TLS"
}

variable "notification_topic_arn" {
  default     = ""
  description = "Notification topic arn"
}

variable "alarm_cpu_threshold_percent" {
  default     = "75"
  description = "CPU threshold alarm level"
}

variable "alarm_memory_threshold_bytes" {
  # 10MB
  default     = "10000000"
  description = "Ram threshold alarm level"
}

variable "alarm_actions" {
  type        = "list"
  description = "Alarm action list"
  default     = []
}

variable "apply_immediately" {
  default     = "false"
  description = "Apply changes immediately"
}

variable "automatic_failover" {
  default     = "false"
  description = "Automatic failover"
}

variable "availability_zones" {
  type        = "list"
  description = "Availability zone ids"
  default     = []
}

variable "zone_id" {
  default     = "false"
  description = "Route53 DNS Zone id"
}

variable "attributes" {
  type    = "list"
  default = []
}

variable "redis-tags" {
  type        = "map"
  description = "Additional tags"
  default     = {}
}

variable "tags" {
  type        = "map"
  description = "Additional tags"
  default     = {}
}
