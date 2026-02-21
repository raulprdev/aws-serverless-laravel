# =============================================================================
# Outputs
# =============================================================================

output "cloudfront_domains" {
  description = "CloudFront distribution domains"
  value = {
    for k, v in local.enabled_sites : k => {
      domain          = v.domain
      cloudfront_url  = aws_cloudfront_distribution.cdn[k].domain_name
      distribution_id = aws_cloudfront_distribution.cdn[k].id
    }
  }
}

output "api_gateway_urls" {
  description = "API Gateway endpoints"
  value = {
    for k, v in local.enabled_sites : k => aws_apigatewayv2_api.http[k].api_endpoint
  }
}

output "sqs_queues" {
  description = "SQS queue URLs"
  value = {
    for k, v in local.enabled_sites : k => {
      jobs_queue = aws_sqs_queue.jobs[k].url
      dlq        = aws_sqs_queue.dlq[k].url
    }
  }
}

output "s3_buckets" {
  description = "S3 asset bucket names"
  value = {
    for k, v in local.enabled_sites : k => aws_s3_bucket.assets[k].bucket
  }
}

output "lambda_functions" {
  description = "Lambda function names"
  value = {
    for k, v in local.enabled_sites : k => {
      web     = aws_lambda_function.web[k].function_name
      worker  = aws_lambda_function.worker[k].function_name
      artisan = aws_lambda_function.artisan[k].function_name
    }
  }
}

output "certificate_validation_records" {
  description = "DNS records to add for certificate validation"
  value = {
    for k, cert in aws_acm_certificate.site : k => [
      for dvo in cert.domain_validation_options : {
        name  = dvo.resource_record_name
        type  = dvo.resource_record_type
        value = dvo.resource_record_value
      }
    ]
  }
}