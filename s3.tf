# =============================================================================
# S3 Buckets for Static Assets
# =============================================================================

resource "aws_s3_bucket" "assets" {
  for_each = local.enabled_sites

  bucket = "${each.value.name}-assets-${data.aws_caller_identity.current.account_id}"

  tags = {
    Site = each.value.name
  }
}

resource "aws_s3_bucket_public_access_block" "assets" {
  for_each = local.enabled_sites

  bucket = aws_s3_bucket.assets[each.key].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "assets" {
  for_each = local.enabled_sites

  bucket = aws_s3_bucket.assets[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowCloudFrontAccess"
      Effect = "Allow"
      Principal = {
        Service = "cloudfront.amazonaws.com"
      }
      Action   = "s3:GetObject"
      Resource = "${aws_s3_bucket.assets[each.key].arn}/*"
      Condition = {
        StringEquals = {
          "AWS:SourceArn" = aws_cloudfront_distribution.cdn[each.key].arn
        }
      }
    }]
  })
}

resource "aws_s3_bucket_cors_configuration" "assets" {
  for_each = local.enabled_sites

  bucket = aws_s3_bucket.assets[each.key].id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["https://${each.value.domain}"]
    max_age_seconds = 3600
  }
}