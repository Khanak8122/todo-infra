terraform {
  backend "s3" {
    bucket  = "todo-app-terraform-state-khanak"   # your bucket name
    key     = "todo-app/terraform.tfstate"         # path inside bucket
    region  = "ap-south-1"
    encrypt = true                                  # encrypts state file at rest
  }
}