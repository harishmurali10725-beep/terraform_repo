resource "aws_sns_topic" "upload_notification" {
  name = var.topic_name
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.upload_notification.arn
  protocol  = "email"
  endpoint  = var.email
}