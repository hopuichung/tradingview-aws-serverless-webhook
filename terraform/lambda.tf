data "archive_file" "receiver" {
  type        = "zip"
  source_dir  = "${path.module}/../src/receiver"
  output_path = "${path.module}/../dist/receiver.zip"
}

data "archive_file" "consumer" {
  type        = "zip"
  source_dir  = "${path.module}/../src/consumer"
  output_path = "${path.module}/../dist/consumer.zip"
}

resource "aws_cloudwatch_log_group" "receiver" {
  name              = "/aws/lambda/tradingview-receiver"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "consumer" {
  name              = "/aws/lambda/tradingview-consumer"
  retention_in_days = 7
}

resource "aws_lambda_function" "receiver" {
  filename         = data.archive_file.receiver.output_path
  source_code_hash = data.archive_file.receiver.output_base64sha256
  function_name    = "tradingview-receiver"
  role             = aws_iam_role.receiver.arn
  handler          = "index.handler"
  runtime          = "nodejs22.x"
  timeout          = 10

  environment {
    variables = {
      WEBHOOK_SECRET = var.webhook_secret
      SQS_QUEUE_URL  = aws_sqs_queue.signals.url
    }
  }
}

resource "aws_lambda_function" "consumer" {
  filename         = data.archive_file.consumer.output_path
  source_code_hash = data.archive_file.consumer.output_base64sha256
  function_name    = "tradingview-consumer"
  role             = aws_iam_role.consumer.arn
  handler          = "index.handler"
  runtime          = "nodejs22.x"
  timeout          = 30

  environment {
    variables = {
      TELEGRAM_BOT_TOKEN = var.telegram_bot_token
      TELEGRAM_CHAT_ID   = var.telegram_chat_id
    }
  }
}

resource "aws_lambda_event_source_mapping" "consumer_sqs" {
  event_source_arn = aws_sqs_queue.signals.arn
  function_name    = aws_lambda_function.consumer.arn
  batch_size       = 1
}
