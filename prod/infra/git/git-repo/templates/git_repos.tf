#create the repo for aws config
resource "aws_codecommit_repository" "aws_repo" {
  repository_name = "${var.aws_repo_name}"
  description     = "Private data for the dev env"
}

#create the repo for gcp config
resource "aws_codecommit_repository" "gcp_repo" {
  repository_name = "${var.gcp_repo_name}"
  description     = "Private data for the dev env"
}

output "git_ssh_aws_repo_url" {
  value = "${aws_codecommit_repository.aws_repo.clone_url_ssh}"
}

output "git_ssh_gcp_repo_url" {
  value = "${aws_codecommit_repository.gcp_repo.clone_url_ssh}"
}