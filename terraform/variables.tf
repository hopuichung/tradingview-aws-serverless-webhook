variable "webhook_secret" {
  description = "Secret token TradingView includes in the alert JSON payload"
  sensitive   = true
}

variable "aws_region" {
  description = "AWS region"
  default     = "eu-west-1"
}

variable "telegram_bot_token" {
  description = "Telegram bot token from @BotFather"
  sensitive   = true
}

variable "telegram_chat_id" {
  description = "Telegram chat or channel ID to send alerts to"
}
