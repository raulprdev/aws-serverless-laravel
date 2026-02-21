# =============================================================================
# Lambda Functions
# =============================================================================

# Security group for Lambda to access RDS
resource "aws_security_group" "lambda" {
  name        = "serverless-laravel-lambda"
  description = "Security group for serverless Laravel Lambda functions"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "serverless-laravel-lambda"
  }
}

# Allow Lambda to connect to RDS
resource "aws_security_group_rule" "rds_from_lambda" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = var.rds_security_group_id
  source_security_group_id = aws_security_group.lambda.id
  description              = "Allow Lambda functions to connect to RDS"
}

# Web Lambda function (handles HTTP requests)
resource "aws_lambda_function" "web" {
  for_each = local.enabled_sites

  function_name = "${each.value.name}-web"
  role          = aws_iam_role.lambda[each.key].arn
  handler       = "public/index.php"
  runtime       = var.lambda_runtime
  timeout       = each.value.lambda_timeout
  memory_size   = each.value.lambda_memory

  # Placeholder - will be replaced by actual deployment
  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256

  layers = [local.bref_layers.php_fpm]

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  environment {
    variables = merge(local.common_env_vars, {
      APP_NAME    = each.value.name
      APP_URL     = "https://${each.value.domain}"
      APP_ENV     = each.value.app_env
      APP_DEBUG   = tostring(each.value.app_debug)
      APP_KEY     = each.value.app_key
      LOG_LEVEL   = each.value.log_level
      DB_DATABASE = each.value.db_name
      SQS_QUEUE   = aws_sqs_queue.jobs[each.key].name
      SQS_PREFIX  = "https://sqs.${data.aws_region.current.name}.amazonaws.com/${data.aws_caller_identity.current.account_id}"
    })
  }

  tags = {
    Site = each.value.name
    Type = "web"
  }
}

# Worker Lambda function (processes SQS messages)
resource "aws_lambda_function" "worker" {
  for_each = local.enabled_sites

  function_name = "${each.value.name}-worker"
  role          = aws_iam_role.lambda[each.key].arn
  handler       = "Bref\\LaravelBridge\\Queue\\QueueHandler"
  runtime       = var.lambda_runtime
  timeout       = each.value.worker_timeout
  memory_size   = each.value.worker_memory

  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256

  layers = [local.bref_layers.php]

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  environment {
    variables = merge(local.common_env_vars, {
      APP_NAME    = each.value.name
      APP_URL     = "https://${each.value.domain}"
      APP_ENV     = each.value.app_env
      APP_DEBUG   = tostring(each.value.app_debug)
      APP_KEY     = each.value.app_key
      LOG_LEVEL   = each.value.log_level
      DB_DATABASE = each.value.db_name
      SQS_QUEUE   = aws_sqs_queue.jobs[each.key].name
      SQS_PREFIX  = "https://sqs.${data.aws_region.current.name}.amazonaws.com/${data.aws_caller_identity.current.account_id}"
    })
  }

  tags = {
    Site = each.value.name
    Type = "worker"
  }
}

# Artisan Lambda function (for running artisan commands)
resource "aws_lambda_function" "artisan" {
  for_each = local.enabled_sites

  function_name = "${each.value.name}-artisan"
  role          = aws_iam_role.lambda[each.key].arn
  handler       = "artisan"
  runtime       = var.lambda_runtime
  timeout       = 120
  memory_size   = 512

  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256

  layers = [local.bref_layers.php, local.bref_layers.console]

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  environment {
    variables = merge(local.common_env_vars, {
      APP_NAME    = each.value.name
      APP_URL     = "https://${each.value.domain}"
      APP_ENV     = each.value.app_env
      APP_DEBUG   = tostring(each.value.app_debug)
      APP_KEY     = each.value.app_key
      LOG_LEVEL   = each.value.log_level
      DB_DATABASE = each.value.db_name
    })
  }

  tags = {
    Site = each.value.name
    Type = "artisan"
  }
}

# SQS event source mapping (triggers worker Lambda when messages arrive)
resource "aws_lambda_event_source_mapping" "sqs" {
  for_each = local.enabled_sites

  event_source_arn = aws_sqs_queue.jobs[each.key].arn
  function_name    = aws_lambda_function.worker[each.key].arn
  batch_size       = each.value.queue_batch_size
  enabled          = true
}

# Placeholder zip for initial deployment
data "archive_file" "placeholder" {
  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = "<?php // Placeholder - deploy real code via CI/CD"
    filename = "public/index.php"
  }
}