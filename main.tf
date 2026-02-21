# =============================================================================
# Serverless Laravel - Main Configuration
# =============================================================================

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment and configure your backend:
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "serverless-laravel/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-state-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(var.tags, {
      Project     = "serverless-laravel"
      ManagedBy   = "terraform"
      Environment = var.environment
    })
  }
}

locals {
  enabled_sites = { for k, v in var.sites : k => v if v.enabled }

  common_env_vars = merge({
    APP_ENV        = "production"
    LOG_CHANNEL    = "stderr"
    CACHE_DRIVER   = "array"
    SESSION_DRIVER = "database"
    DB_CONNECTION  = "mysql"
    DB_HOST        = var.db_host
    DB_PORT        = tostring(var.db_port)
    DB_USERNAME    = var.db_username
    DB_PASSWORD    = var.db_password
  }, var.custom_env_vars)
}

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# Bref Lambda layers - hardcoded ARNs (can't query Bref's account)
# Update versions from: https://bref.sh/docs/runtimes/
locals {
  bref_layers = {
    php_fpm = "arn:aws:lambda:${var.aws_region}:534081306603:layer:php-${var.php_version}-fpm:${var.bref_layer_version}"
    php     = "arn:aws:lambda:${var.aws_region}:534081306603:layer:php-${var.php_version}:${var.bref_layer_version}"
    console = "arn:aws:lambda:${var.aws_region}:534081306603:layer:console:${var.bref_console_version}"
  }
}