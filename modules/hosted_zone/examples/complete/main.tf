provider "aws" {
  region = "eu-west-1"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "hosted_zone" {
  #checkov:skip=CKV_AWS_158: "Ensure that CloudWatch Log Group is encrypted by KMS"
  source = "../.."

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  resource_name_prefix = "example"
  domain_name          = "example.com"

  enable_dnssec        = true
  enable_query_logging = true
  certificate_regions  = "both"
}
