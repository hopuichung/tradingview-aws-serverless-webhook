resource "aws_sqs_queue" "dlq" {
  name                      = "tradingview-signals-dlq"
  message_retention_seconds = 1209600 # 14 days
}

resource "aws_sqs_queue" "signals" {
  name                       = "tradingview-signals"
  visibility_timeout_seconds = 60
  message_retention_seconds  = 86400 # 1 day

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
}
