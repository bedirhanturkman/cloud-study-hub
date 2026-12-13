terraform {
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    key          = "application/aws/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
