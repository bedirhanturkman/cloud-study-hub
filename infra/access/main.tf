terraform {
  required_version = ">= 1.10, < 2.0"
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    region       = "eu-north-1"
    key          = "access/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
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
  table     = "arn:aws:dynamodb:eu-north-1:906635433820:table/cloud-study-hub"
  bucket    = "arn:aws:s3:::cloud-study-hub-files-906635433820"
  secret    = "arn:aws:secretsmanager:eu-north-1:906635433820:secret:cloud-study-hub/metadata-hmac-??????"
  functions = [for n in ["api", "file-processor"] : "arn:aws:lambda:eu-north-1:906635433820:function:cloud-study-hub-${n}"]
  logs      = [for n in ["api", "file-processor"] : "arn:aws:logs:eu-north-1:906635433820:log-group:/aws/lambda/cloud-study-hub-${n}:*"]
  gateway   = "arn:aws:apigateway:eu-north-1::/apis/rchuarhr1l"
}
resource "aws_iam_role" "runtime" {
  for_each           = toset(["api", "file-processor"])
  name               = each.key
  path               = "/cloud-study-hub/runtime/"
  assume_role_policy = jsonencode({ Version = "2012-10-17", Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "lambda.amazonaws.com" } }] })
}
resource "aws_iam_role_policy" "runtime" {
  for_each = aws_iam_role.runtime
  role     = each.value.id
  name     = "study-data"
  policy = jsonencode({ Version = "2012-10-17", Statement = concat([
    { Effect = "Allow", Action = each.key == "api" ? ["dynamodb:GetItem", "dynamodb:Query", "dynamodb:PutItem", "dynamodb:UpdateItem", "dynamodb:DeleteItem"] : ["dynamodb:GetItem", "dynamodb:UpdateItem"], Resource = local.table },
    { Effect = "Allow", Action = each.key == "api" ? ["s3:PutObject", "s3:GetObjectVersion"] : ["s3:GetObjectVersion"], Resource = "${local.bucket}/uploads/*" },
    { Effect = "Allow", Action = "s3:DeleteObjectVersion", Resource = "${local.bucket}/uploads/????????-????-????-????-????????????/????????-????-????-????-????????????/????????-????-????-????-????????????" },
    { Effect = "Allow", Action = "secretsmanager:GetSecretValue", Resource = local.secret },
    { Effect = "Allow", Action = ["logs:CreateLogStream", "logs:PutLogEvents"], Resource = "arn:aws:logs:eu-north-1:906635433820:log-group:/aws/lambda/cloud-study-hub-${each.key}:log-stream:*" }
    ], each.key == "api" ? [{
      Effect    = "Allow", Action = "s3:ListBucketVersions", Resource = local.bucket,
      Condition = { StringLike = { "s3:prefix" = "uploads/????????-????-????-????-????????????/????????-????-????-????-????????????/????????-????-????-????-????????????" } }
  }] : []) })
}
locals {
  read = [
    { Effect = "Allow", Action = ["s3:ListBucket", "s3:GetBucket*", "s3:GetEncryptionConfiguration", "s3:GetLifecycleConfiguration", "s3:GetAccelerateConfiguration", "s3:GetReplicationConfiguration", "s3:GetBucketObjectLockConfiguration"], Resource = local.bucket },
    { Effect = "Allow", Action = ["logs:DescribeLogGroups"], Resource = "*", Condition = { StringEquals = { "aws:RequestedRegion" = "eu-north-1" } } },
    { Effect = "Allow", Action = "logs:ListTagsLogGroup", Resource = local.logs },
    { Effect = "Allow", Action = "logs:ListTagsForResource", Resource = [for arn in local.logs : trimsuffix(arn, ":*")] },
    { Effect = "Allow", Action = "s3:ListTagsForResource", Resource = local.bucket },
    { Effect = "Allow", Action = ["secretsmanager:DescribeSecret", "secretsmanager:GetResourcePolicy"], Resource = local.secret },
    { Effect = "Allow", Action = ["lambda:GetPolicy", "lambda:GetFunctionCodeSigningConfig", "lambda:GetRuntimeManagementConfig", "lambda:ListVersionsByFunction"], Resource = local.functions }
  ]
  deploy = [
    { Effect = "Allow", Action = ["s3:CreateBucket", "s3:PutBucketPublicAccessBlock", "s3:PutBucketVersioning", "s3:PutEncryptionConfiguration", "s3:PutBucketCORS", "s3:PutBucketNotification", "s3:PutBucketTagging"], Resource = local.bucket },
    { Effect = "Allow", Action = ["logs:CreateLogGroup", "logs:PutRetentionPolicy", "logs:TagResource"], Resource = local.logs },
    { Effect = "Allow", Action = ["secretsmanager:CreateSecret", "secretsmanager:TagResource"], Resource = local.secret },
    { Effect = "Allow", Action = "lambda:AddPermission", Resource = local.functions, Condition = { StringEquals = { "lambda:Principal" = ["apigateway.amazonaws.com", "s3.amazonaws.com"] } } }
  ]
}
resource "aws_iam_role_policy" "ci" {
  for_each = toset(["plan", "production"])
  role     = "cloud-study-hub-ci-${each.key}"
  name     = "study-application-resources"
  policy = jsonencode({ Version = "2012-10-17", Statement = concat(local.read, [for s in local.deploy : s if each.key == "production"],
  [{ Effect = "Allow", Action = each.key == "plan" ? ["apigateway:GET"] : ["apigateway:GET", "apigateway:PATCH", "apigateway:POST", "apigateway:PUT"], Resource = [local.gateway, "${local.gateway}/*"] }]) })
}
data "azurerm_user_assigned_identity" "plan" {
  name                = "cloud-study-hub-ci-plan"
  resource_group_name = "cloud-study-hub-identity"
}
resource "azurerm_role_assignment" "site_read" {
  scope                = "/subscriptions/3a67a7fc-a22b-49ba-ad1b-0188781c78d1/resourceGroups/cloud-study-hub-app/providers/Microsoft.Storage/storageAccounts/cshweb1jzpe9no"
  principal_id         = data.azurerm_user_assigned_identity.plan.principal_id
  role_definition_name = "Storage Blob Data Reader"
}
