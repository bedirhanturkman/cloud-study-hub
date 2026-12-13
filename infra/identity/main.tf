terraform {
  required_version = ">= 1.10, < 2.0"
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    region       = "eu-north-1"
    key          = "identity/terraform.tfstate"
    use_lockfile = true
    encrypt      = true
  }
  required_providers {
    aws     = { source = "hashicorp/aws", version = "= 6.75.0" }
    azurerm = { source = "hashicorp/azurerm", version = "= 4.81.0" }
  }
}
provider "aws" {
  region              = "eu-north-1"
  allowed_account_ids = ["906635433820"]
}
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
  storage_use_azuread             = true
}
locals {
  environments = toset(["plan", "production"])
  issuer       = "https://token.actions.githubusercontent.com"
  subject      = "repo:bedirhanturkman@200201174/cloud-study-hub@1493688066:environment:"
  bucket       = "arn:aws:s3:::cloud-study-hub-tf-state-1jzpe9no"
  key          = "application/aws/terraform.tfstate"
  lambda       = "arn:aws:lambda:eu-north-1:906635433820:function:cloud-study-hub-"
  table        = "arn:aws:dynamodb:eu-north-1:906635433820:table/cloud-study-hub"
}
resource "aws_iam_openid_connect_provider" "github" {
  url            = local.issuer
  client_id_list = ["sts.amazonaws.com"]
}
resource "aws_iam_role" "ci" {
  for_each = local.environments
  name     = "cloud-study-hub-ci-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow", Action = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Condition = { StringEquals = {
        "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        "token.actions.githubusercontent.com:sub" = "${local.subject}${each.key}"
      } }
    }]
  })
}
resource "aws_iam_role_policy" "application" {
  for_each = local.environments
  role     = aws_iam_role.ci[each.key].id
  name     = "application-only"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      { Effect = "Allow", Action = "s3:ListBucket", Resource = local.bucket, Condition = { StringLike = { "s3:prefix" = [local.key, "env:/*"] } } },
      { Effect = "Allow", Action = each.key == "plan" ? ["s3:GetObject"] : ["s3:GetObject", "s3:PutObject"], Resource = "${local.bucket}/${local.key}" },
      { Effect = "Allow", Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"], Resource = "${local.bucket}/${local.key}.tflock" },
      { Effect = "Allow", Action = ["lambda:GetFunction", "lambda:GetFunctionConfiguration", "lambda:ListTags"], Resource = ["${local.lambda}api", "${local.lambda}file-processor"] },
      { Effect = "Allow", Action = ["dynamodb:DescribeTable", "dynamodb:DescribeTimeToLive", "dynamodb:ListTagsOfResource", "dynamodb:DescribeContinuousBackups"], Resource = local.table }
      ], [for statement in [
        { Effect = "Allow", Action = ["lambda:CreateFunction", "lambda:UpdateFunctionCode", "lambda:UpdateFunctionConfiguration", "lambda:TagResource"], Resource = ["${local.lambda}api", "${local.lambda}file-processor"] },
        { Effect = "Allow", Action = ["dynamodb:CreateTable", "dynamodb:UpdateTable", "dynamodb:TagResource"], Resource = local.table },
        { Effect = "Allow", Action = "iam:PassRole", Resource = [for n in ["api", "file-processor"] : "arn:aws:iam::906635433820:role/cloud-study-hub/runtime/${n}"], Condition = { StringEquals = { "iam:PassedToService" = "lambda.amazonaws.com" } } }
    ] : statement if each.key == "production"])
  })
}
output "aws_role_arns" { value = { for k, r in aws_iam_role.ci : k => r.arn } }
