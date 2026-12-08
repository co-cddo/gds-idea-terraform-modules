resource "aws_route53_zone" "this" {
  name = var.domain_name
}

data "aws_route53_zone" "parent" {
  count = var.parent_domain_name == "" ? 0 : 1

  name = var.parent_domain_name
}

resource "aws_route53_record" "ns_delegation" {
  count = var.parent_domain_name == "" ? 0 : 1

  zone_id = data.aws_route53_zone.parent[count.index].zone_id
  name    = aws_route53_zone.this.name
  type    = "NS"
  ttl     = "30"
  records = aws_route53_zone.this.name_servers
}

resource "aws_route53_record" "alias" {
  #checkov:skip=CKV2_AWS_23: "Route53 A Record has Attached Resource"
  count = var.alias_name == "" || var.alias_zone_id == "" ? 0 : 1

  zone_id = aws_route53_zone.this.zone_id
  name    = aws_route53_zone.this.name
  type    = "A"

  alias {
    name                   = var.alias_name
    zone_id                = var.alias_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_hosted_zone_dnssec" "this" {
  count = var.enable_dnssec ? 1 : 0

  hosted_zone_id = aws_route53_zone.this.zone_id

  depends_on = [
    aws_route53_key_signing_key.this
  ]
}

resource "aws_route53_key_signing_key" "this" {
  count = var.enable_dnssec ? 1 : 0

  hosted_zone_id             = aws_route53_zone.this.zone_id
  name                       = "${var.resource_name_prefix}_${var.domain_name}"
  key_management_service_arn = aws_kms_key.this[0].arn
  status                     = "ACTIVE"
}

resource "aws_kms_key" "this" {
  count    = var.enable_dnssec ? 1 : 0
  provider = aws.us_east_1

  customer_master_key_spec = "ECC_NIST_P256"
  deletion_window_in_days  = 7
  key_usage                = "SIGN_VERIFY"
  policy = jsonencode({
    Statement = [
      {
        Action = [
          "kms:DescribeKey",
          "kms:GetPublicKey",
          "kms:Sign",
        ],
        Effect = "Allow"
        Principal = {
          Service = "dnssec-route53.amazonaws.com"
        }
        Sid      = "Allow Route 53 DNSSEC Service",
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:route53:::hostedzone/*"
          }
        }
      },
      {
        Action = "kms:CreateGrant",
        Effect = "Allow"
        Principal = {
          Service = "dnssec-route53.amazonaws.com"
        }
        Sid      = "Allow Route 53 DNSSEC Service to CreateGrant",
        Resource = "*"
        Condition = {
          Bool = {
            "kms:GrantIsForAWSResource" = "true"
          }
        }
      },
      {
        Action = "kms:*"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Resource = "*"
        Sid      = "Enable IAM User Permissions"
      },
    ]
    Version = "2012-10-17"
  })

  lifecycle {
    precondition {
      condition     = data.aws_region.us_east_1.region == "us-east-1"
      error_message = "The aws.us_east_1 provider passed into this module must be configured for the us-east-1 region (AWS requirement for Route 53 DNSSEC signing keys)."
    }
  }
}
