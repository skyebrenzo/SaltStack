#access must be configured via .aws/credentials (use aws cli tool)
provider "aws" {
  profile = "${var.aws_env}"
  region  = "${var.aws_region}"
}
