resource "aws_s3_bucket" "example" {
  bucket = var.bucket_name

  tags = {
    Name = "Terraform demo bucket"
  }
}

data "aws_secretsmanager_secret" "secret_arn" {
  name = "s3_bucket_arn"
}

data "aws_secretsmanager_secret_version" "my_secret_value" {
  secret_id = data.aws_secretsmanager_secret.secret_arn.id
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_object" "json_upload" {
  bucket = aws_s3_bucket.example.id
  key    = "data.json"
  source = "data.json"
}

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_arn
  principal     = "s3.amazonaws.com"
  source_arn    = jsondecode(data.aws_secretsmanager_secret_version.my_secret_value.secret_string)["s3_bucket_arn"]
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.example.id

  lambda_function {
    lambda_function_arn = var.lambda_function_arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_s3]
}