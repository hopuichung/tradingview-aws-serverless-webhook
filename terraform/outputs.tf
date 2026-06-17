output "webhook_url" {
  description = "Paste this URL into TradingView alert > Webhook URL"
  value       = "${aws_apigatewayv2_stage.default.invoke_url}/webhook"
}
