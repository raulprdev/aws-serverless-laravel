# =============================================================================
# ACM Certificates (must be in us-east-1 for CloudFront)
# =============================================================================

resource "aws_acm_certificate" "site" {
  for_each = local.enabled_sites

  domain_name               = each.value.domain
  subject_alternative_names = each.value.domain_aliases
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Site = each.value.name
  }
}

resource "aws_acm_certificate_validation" "site" {
  for_each = local.enabled_sites

  certificate_arn         = aws_acm_certificate.site[each.key].arn
  validation_record_fqdns = [for record in aws_acm_certificate.site[each.key].domain_validation_options : record.resource_record_name]
}