terraform {
  backend "s3" {
    bucket       = "ansibleprashant137"
    key          = "devsecops/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
