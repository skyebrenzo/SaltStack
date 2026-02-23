variable "enabled" {
  description = "Set to false to prevent the module from creating any resources"
  default     = "true"
}

variable "domain" {
  default = "symphony.com"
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

variable "zone_id" {
  default     = ""
  description = "Route53 DNS Zone id"
}

variable "records" {
  type        = "list"
  description = "Records"
}

variable "type" {
  default     = "CNAME"
  description = "Type"
}

variable "ttl" {
  default     = "300"
  description = "The TTL of the record to add to the DNS zone to complete certificate validation"
}
