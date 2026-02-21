# =============================================================================
# SQS Queues
# =============================================================================

resource "aws_sqs_queue" "jobs" {
  for_each = local.enabled_sites

  name                       = "${each.value.name}-jobs"
  visibility_timeout_seconds = each.value.queue_visibility_timeout
  message_retention_seconds  = 1209600 # 14 days
  receive_wait_time_seconds  = 20      # Long polling

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = 3
  })

  tags = {
    Site = each.value.name
  }
}

resource "aws_sqs_queue" "dlq" {
  for_each = local.enabled_sites

  name                      = "${each.value.name}-dlq"
  message_retention_seconds = 1209600 # 14 days

  tags = {
    Site = each.value.name
  }
}