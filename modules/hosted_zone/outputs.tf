output "name" {
  description = "Domain name"
  value       = aws_route53_zone.this.name
}

output "hosted_zone_id" {
  description = "Hosted Zone ID of the domain name"
  value       = aws_route53_zone.this.zone_id
}

output "name_servers" {
  description = "Hosted zone name servers"
  value       = aws_route53_zone.this.name_servers
}

output "certificate_arn" {
  description = "ARN of the validated regional ACM certificate (null unless certificate_regions is \"regional\" or \"both\")."
  value       = local.create_regional_certificate ? aws_acm_certificate_validation.regional[0].certificate_arn : null
}

output "certificate_arn_global" {
  description = "ARN of the validated global (us-east-1) ACM certificate (null unless certificate_regions is \"global\" or \"both\")."
  value       = local.create_global_certificate ? aws_acm_certificate_validation.global[0].certificate_arn : null
}
