resource "aws_route53_record" "redis_vanity" {
  count   = "${var.enabled == "true" ? 1 : 0}"
  zone_id = "${var.zone_id}"
  name    = "${var.vanity_name}"
  type    = "${var.type}"
  ttl     = "${var.ttl}"
  records = ["${var.records}"]
}

output "hostname" {
  value       = "${join("", aws_route53_record.redis_vanity.*.fqdn)}"
  description = "Vanity Name to store in Consul"
}
