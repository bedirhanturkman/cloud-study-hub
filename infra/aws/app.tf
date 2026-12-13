terraform {
  required_providers {
    aws     = { source = "hashicorp/aws", version = "= 6.75.0" }
    archive = { source = "hashicorp/archive", version = "~> 2.7" }
  }
}
provider "aws" {
  region              = "eu-north-1"
  allowed_account_ids = ["906635433820"]
}
variable "frontend_origin" {
  type    = string
  default = "https://cshweb1jzpe9no.z16.web.core.windows.net"
  validation {
    condition     = var.frontend_origin == null ? true : can(regex("^https://[a-z0-9.]+[.]web[.]core[.]windows[.]net$", var.frontend_origin))
    error_message = "Set the exact Azure website HTTPS origin, without a path."
  }
}
locals {
  origins   = compact(["http://localhost:5173", var.frontend_origin])
  functions = toset(["api", "file-processor"])
}
resource "aws_dynamodb_table" "app" {
  name         = "cloud-study-hub"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "PK"
  range_key    = "SK"
  attribute {
    name = "PK"
    type = "S"
  }
  attribute {
    name = "SK"
    type = "S"
  }
}
resource "aws_s3_bucket" "upload" { bucket = "cloud-study-hub-files-906635433820" }
resource "aws_s3_bucket_public_access_block" "upload" {
  bucket                  = aws_s3_bucket.upload.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_versioning" "upload" {
  bucket = aws_s3_bucket.upload.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "upload" {
  bucket = aws_s3_bucket.upload.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}
resource "aws_s3_bucket_cors_configuration" "upload" {
  bucket = aws_s3_bucket.upload.id
  cors_rule {
    allowed_origins = local.origins
    allowed_methods = ["POST"]
    allowed_headers = ["Content-Type"]
    max_age_seconds = 300
  }
}
resource "aws_secretsmanager_secret" "metadata" {
  name                    = "cloud-study-hub/metadata-hmac"
  recovery_window_in_days = 7
}
resource "aws_cloudwatch_log_group" "lambda" {
  for_each          = local.functions
  name              = "/aws/lambda/cloud-study-hub-${each.key}"
  retention_in_days = 7
}
data "archive_file" "code" {
  type             = "zip"
  source_file      = "${path.module}/../../backend/app.py"
  output_file_mode = "0644"
  output_path      = "${path.module}/.terraform/study.zip"
}
resource "aws_lambda_function" "app" {
  for_each         = local.functions
  function_name    = "cloud-study-hub-${each.key}"
  role             = "arn:aws:iam::906635433820:role/cloud-study-hub/runtime/${each.key}"
  runtime          = "python3.12"
  handler          = each.key == "api" ? "app.api" : "app.process"
  filename         = data.archive_file.code.output_path
  source_code_hash = data.archive_file.code.output_base64sha256
  memory_size      = 256
  timeout          = 25
  environment {
    variables = { TABLE = aws_dynamodb_table.app.name, BUCKET = aws_s3_bucket.upload.id, SECRET = aws_secretsmanager_secret.metadata.arn }
  }
  depends_on = [aws_cloudwatch_log_group.lambda]
}
resource "aws_lambda_permission" "s3" {
  statement_id   = "AllowStudyUploads"
  action         = "lambda:InvokeFunction"
  function_name  = aws_lambda_function.app["file-processor"].function_name
  principal      = "s3.amazonaws.com"
  source_account = "906635433820"
  source_arn     = aws_s3_bucket.upload.arn
}
resource "aws_s3_bucket_notification" "upload" {
  bucket = aws_s3_bucket.upload.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.app["file-processor"].arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }
  depends_on = [aws_lambda_permission.s3, aws_s3_bucket_versioning.upload]
}
resource "aws_apigatewayv2_api" "app" {
  name          = "cloud-study-hub"
  protocol_type = "HTTP"
  tags          = { Project = "CloudStudyHub" }
  cors_configuration {
    allow_origins = local.origins
    allow_methods = ["GET", "POST", "PATCH", "DELETE", "OPTIONS"]
    allow_headers = ["Authorization", "Content-Type"]
    max_age       = 300
  }
}
resource "aws_apigatewayv2_authorizer" "entra" {
  api_id           = aws_apigatewayv2_api.app.id
  name             = "entra-v2"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  jwt_configuration {
    audience = ["10380d0a-d824-41c7-98b2-196065584989"]
    issuer   = "https://login.microsoftonline.com/b8b7ef8c-e69e-47a0-a46a-64c5436ee347/v2.0"
  }
}
resource "aws_apigatewayv2_integration" "api" {
  api_id                 = aws_apigatewayv2_api.app.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.app["api"].invoke_arn
  payload_format_version = "2.0"
}
resource "aws_apigatewayv2_route" "app" {
  for_each             = toset(["GET /tasks", "POST /tasks", "PATCH /tasks/{id}", "DELETE /tasks/{id}", "GET /files", "POST /files/uploads", "GET /files/{id}/download", "DELETE /files/{id}"])
  api_id               = aws_apigatewayv2_api.app.id
  route_key            = each.value
  authorization_type   = "JWT"
  authorization_scopes = ["access_as_user"]
  authorizer_id        = aws_apigatewayv2_authorizer.entra.id
  target               = "integrations/${aws_apigatewayv2_integration.api.id}"
}
resource "aws_apigatewayv2_stage" "app" {
  api_id      = aws_apigatewayv2_api.app.id
  name        = "$default"
  auto_deploy = true
  default_route_settings {
    throttling_burst_limit = 20
    throttling_rate_limit  = 10
  }
}
resource "aws_lambda_permission" "api" {
  statement_id  = "AllowStudyGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.app["api"].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.app.execution_arn}/*/*"
}
output "api_url" { value = aws_apigatewayv2_api.app.api_endpoint }
