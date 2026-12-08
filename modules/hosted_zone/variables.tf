variable "resource_name_prefix" {
  type        = string
  description = "A prefix for resources names"
}

variable "domain_name" {
  type        = string
  description = "Domain name"
}

variable "parent_domain_name" {
  type        = string
  description = "Parent domain name, add if you want name servers records to be created in parent hosted zone"
  default     = ""
}

variable "alias_name" {
  type        = string
  description = "Hosted zone alias name"
  default     = ""
}

variable "alias_zone_id" {
  type        = string
  description = "Hosted zone alias zone id"
  default     = ""
}

variable "enable_dnssec" {
  type        = bool
  description = "Enable DNSSEC signing for the hosted zone. Requires this module to be instantiated with a provider configured for the us-east-1 region, regardless of where the zone itself lives (AWS requirement for the KMS signing key)."
  default     = false
}

variable "enable_query_logging" {
  type        = bool
  description = "Enable Route 53 query logging to CloudWatch Logs. Requires this module to be instantiated with a provider configured for the us-east-1 region (AWS requirement for the query log CloudWatch log group)."
  default     = false
}

variable "certificate_regions" {
  type        = string
  description = "Where to create the ACM certificate(s) for domain_name: \"global\" creates one certificate in us-east-1 (e.g. for CloudFront), \"regional\" creates one certificate in the default provider's region, \"both\" creates one of each."
  default     = "regional"

  validation {
    condition     = contains(["global", "regional", "both"], var.certificate_regions)
    error_message = "certificate_regions must be one of: \"global\", \"regional\", \"both\"."
  }
}
