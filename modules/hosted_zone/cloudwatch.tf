resource "aws_route53_query_log" "this" {
  count = var.enable_query_logging ? 1 : 0

  depends_on = [aws_cloudwatch_log_resource_policy.this]

  cloudwatch_log_group_arn = aws_cloudwatch_log_group.this[0].arn
  zone_id                  = aws_route53_zone.this.zone_id
}

resource "aws_cloudwatch_log_group" "this" {
  count    = var.enable_query_logging ? 1 : 0
  provider = aws.us_east_1

  name              = "/${var.resource_name_prefix}/${var.domain_name}"
  retention_in_days = 365

  lifecycle {
    precondition {
      condition     = data.aws_region.us_east_1.region == "us-east-1"
      error_message = "The aws.us_east_1 provider passed into this module must be configured for the us-east-1 region (AWS requirement for Route 53 query logging)."
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "this" {
  count    = var.enable_query_logging ? 1 : 0
  provider = aws.us_east_1

  policy_document = data.aws_iam_policy_document.query_logging[0].json
  policy_name     = "${var.resource_name_prefix}_${var.domain_name}"
}

data "aws_iam_policy_document" "query_logging" {
  count = var.enable_query_logging ? 1 : 0

  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:${data.aws_region.us_east_1.region}:${data.aws_caller_identity.current.account_id}:log-group:${aws_cloudwatch_log_group.this[0].name}:*"]

    principals {
      identifiers = ["route53.amazonaws.com"]
      type        = "Service"
    }
  }
}
