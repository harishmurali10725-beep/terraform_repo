provider "aws" {
  region = "us-east-1"
}

# ---------------- S3 BUCKET ----------------

resource "aws_s3_bucket" "example" {
  bucket = "habibi-321-123"

  tags = {
    Name = "Terraform demo bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Upload JSON file

resource "aws_s3_object" "json_upload" {
  bucket = aws_s3_bucket.example.id
  key    = "data.json"
  source = "data.json"
}

# ---------------- SNS ----------------

resource "aws_sns_topic" "upload_notification" {
  name = "s3-upload-notification"
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.upload_notification.arn
  protocol  = "email"
  endpoint  = "126018016@sastra.ac.in"  # Your actual email
}

# ---------------- LAMBDA FUNCTION ----------------

resource "aws_iam_role" "lambda_role" {
  name = "s3_lambda_sns_role"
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
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "sns_publish" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSNSFullAccess"
}

resource "aws_lambda_function" "s3_trigger_lambda" {

  filename      = "lambda_function.zip"
  function_name = "s3_trigger_lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.12"

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.upload_notification.arn
    }
  }
}

# Allow S3 to trigger Lambda

resource "aws_lambda_permission" "allow_s3" {

  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_trigger_lambda.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.example.arn
}

# ---------------- S3 EVENT TRIGGER ----------------

resource "aws_s3_bucket_notification" "bucket_notification" {

  bucket = aws_s3_bucket.example.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.s3_trigger_lambda.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_s3]
}