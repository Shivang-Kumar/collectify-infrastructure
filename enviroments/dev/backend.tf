terraform {
  backend "s3" {
    bucket       = "collectify-terraform-state-173322644047-eu-north-1"
    key          = "collectify/dev/terraform.tfstate"
    region       = "eu-north-1"
    profile      = "collectify"
    encrypt      = true
    use_lockfile = true
  }
}