# =============================================================================
# IAM Roles and Policies
# =============================================================================

resource "aws_iam_role" "lambda" {
  for_each = local.enabled_sites

  name = "${each.value.name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = {
    Site = each.value.name
  }
}

resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  for_each = local.enabled_sites

  role       = aws_iam_role.lambda[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_iam_role_policy" "sqs" {
  for_each = local.enabled_sites

  name = "sqs-access"
  role = aws_iam_role.lambda[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes", "sqs:GetQueueUrl"]
      Resource = [aws_sqs_queue.jobs[each.key].arn, aws_sqs_queue.dlq[each.key].arn]
    }]
  })
}

resource "aws_iam_role_policy" "secrets" {
  for_each = local.enabled_sites

  name = "secrets-access"
  role = aws_iam_role.lambda[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = ["arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:${each.value.name}/*"]
    }]
  })
}

resource "aws_iam_role_policy" "s3" {
  for_each = local.enabled_sites

  name = "s3-access"
  role = aws_iam_role.lambda[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
      Resource = ["${aws_s3_bucket.assets[each.key].arn}/*"]
    }]
  })
}