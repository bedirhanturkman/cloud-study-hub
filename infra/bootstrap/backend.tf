terraform {
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
