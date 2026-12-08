locals {
  create_regional_certificate = contains(["regional", "both"], var.certificate_regions)
  create_global_certificate   = contains(["global", "both"], var.certificate_regions)
}

# Regional certificate, created in whatever region the default "aws" provider is configured for.
resource "aws_acm_certificate" "regional" {
  count = local.create_regional_certificate ? 1 : 0

  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "record_ssl_regional" {
  for_each = local.create_regional_certificate ? {
    for dvo in aws_acm_certificate.regional[0].domain_validation_options : dvo.domain_name => {
      name    = dvo.resource_record_name
      record  = dvo.resource_record_value
      type    = dvo.resource_record_type
      zone_id = aws_route53_zone.this.zone_id
    }
  } : {}

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = each.value.zone_id
}

resource "aws_acm_certificate_validation" "regional" {
  count = local.create_regional_certificate ? 1 : 0

  certificate_arn         = aws_acm_certificate.regional[0].arn
  validation_record_fqdns = [for record in aws_route53_record.record_ssl_regional : record.fqdn]
}

# Global certificate, created in us-east-1 (e.g. for use with CloudFront), via the aws.us_east_1 provider.
resource "aws_acm_certificate" "global" {
  count    = local.create_global_certificate ? 1 : 0
  provider = aws.us_east_1

  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "record_ssl_global" {
  for_each = local.create_global_certificate ? {
    for dvo in aws_acm_certificate.global[0].domain_validation_options : dvo.domain_name => {
      name    = dvo.resource_record_name
      record  = dvo.resource_record_value
      type    = dvo.resource_record_type
      zone_id = aws_route53_zone.this.zone_id
    }
  } : {}

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = each.value.zone_id
}

resource "aws_acm_certificate_validation" "global" {
  count    = local.create_global_certificate ? 1 : 0
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.global[0].arn
  validation_record_fqdns = [for record in aws_route53_record.record_ssl_global : record.fqdn]
}
