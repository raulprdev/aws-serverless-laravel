# =============================================================================
# Serverless Laravel - Variables
# =============================================================================
# Global variables that apply to all sites or reference existing infrastructure.
# Site-specific configuration is defined in locals.sites (see main.tf)
# =============================================================================

# -----------------------------------------------------------------------------
# General
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
  default     = "production"
}

# -----------------------------------------------------------------------------
# Network - References to existing VPC (from shared-hosting)
# Lambda needs VPC access to connect to RDS
# -----------------------------------------------------------------------------

variable "vpc_id" {
  description = "VPC ID where Lambda will run (to access RDS)"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Lambda functions"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID of RDS (to allow Lambda access)"
  type        = string
}

# -----------------------------------------------------------------------------
# Database - Shared RDS instance
# -----------------------------------------------------------------------------

variable "db_host" {
  description = "RDS endpoint (shared database host)"
  type        = string
}

variable "db_port" {
  description = "RDS port"
  type        = number
  default     = 3306
}

variable "db_username" {
  description = "Database username"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "custom_env_vars" {
  description = "Additional environment variables for Lambda functions (e.g., API keys, service configs)"
  type        = map(string)
  default     = {}
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Lambda Defaults
# These can be overridden per-site in locals.sites
# -----------------------------------------------------------------------------

variable "lambda_runtime" {
  description = "Lambda runtime (Bref provides PHP runtimes)"
  type        = string
  default     = "provided.al2"
}

variable "php_version" {
  description = "PHP version for Bref layer (82 = PHP 8.2)"
  type        = string
  default     = "82"
}

variable "bref_layer_version" {
  description = "Bref PHP layer version (check https://bref.sh/docs/runtimes/)"
  type        = number
  default     = 86
}

variable "bref_console_version" {
  description = "Bref console layer version"
  type        = number
  default     = 86
}

variable "default_lambda_memory" {
  description = "Default memory for web Lambda (MB)"
  type        = number
  default     = 1024
}

variable "default_lambda_timeout" {
  description = "Default timeout for web Lambda (seconds). Max 28 for API Gateway."
  type        = number
  default     = 28
}

variable "default_worker_memory" {
  description = "Default memory for worker Lambda (MB)"
  type        = number
  default     = 512
}

variable "default_worker_timeout" {
  description = "Default timeout for worker Lambda (seconds). Max 900."
  type        = number
  default     = 120
}

# -----------------------------------------------------------------------------
# Sites (defined in terraform.tfvars)
# -----------------------------------------------------------------------------

variable "sites" {
  description = "Map of sites to deploy"
  type = map(object({
    name                     = string
    domain                   = string
    domain_aliases           = optional(list(string), [])
    db_name                  = string
    app_key                  = string
    lambda_memory            = optional(number, 1024)
    lambda_timeout           = optional(number, 28)
    worker_memory            = optional(number, 512)
    worker_timeout           = optional(number, 120)
    queue_batch_size         = optional(number, 1)
    queue_visibility_timeout = optional(number, 180)
    app_env                  = optional(string, "production")
    app_debug                = optional(bool, false)
    log_level                = optional(string, "error")
    enabled                  = optional(bool, true)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}