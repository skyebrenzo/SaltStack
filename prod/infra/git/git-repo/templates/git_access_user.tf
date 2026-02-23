#create the user for git access
resource "aws_iam_user" "git_user" {
  name = "git_pillar_management"
}

#upload the ssh public key for access
resource "aws_iam_user_ssh_key" "git_ssh_key" {
  username = "${aws_iam_user.git_user.name}"
  encoding = "PEM"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCZy7VJQ9m7T0DESYSH3dwqLPq9HEY7CWww0LiBO2G8iDwEi2tgxQoaMyumJNASXCPETpOxjhl93aCt1crK9RQJd9+giDuAe0HQWR+G+oclK/FBucHEGOFnNbKO6pcNO1Rw8WhpvZHejD9afUvKSzUac9GOfElCHY2yyObFOtOrk06DuMcPOEeEVtXdFTgbF36HbfAcdrIX+iVWVLwcG8eqku3szlBcxZRFbdFHCj9IPA/p8AI6E4NSVVTFdfXNElKQtAQMZex9u97R2EwKiYX44HRMa+gYd0ZuvYlS/27G0TJzyJIewZeNajrqXlySGcjJT8ZVGSbMx1KfZY6EAd4TKtHs04HpehXI3ebdxqkit9Mjbscq5YwRUoqDteRknaOCPqsnpCUoTZ5AIE7ZFeiSZJPu3Bml/z7eCK9ZLhiWRYOqOdkJDhaZB01cZPZ5AlEYw/S5DUWOTbreepJ4thT19xt2w1vZmjBJinTxa7HR3TdE+JlB6CtDX2sWWIBUvw4AuVllqPRT4rpB/8Anq6bLWk669bnuikem6PdQUFKLLQ0olxruAfKS3uxqrc3fqZet6XtSIuRcmkdA/M4PtUL37urtv/ze/IC6KcI3Y+8Y89itkiYa/Q5sCfG5Z5rgmJhjrEBF0SQrGwlBBPNu0a/BYE5p1BHbSDTK6J7wHkWLPw== salt@dev-salt1.symphony.com"
}

#grant full access to codecommit
resource "aws_iam_user_policy" "git_full_access" {
  name = "code_commit_full_access"
  user = "${aws_iam_user.git_user.name}"

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "codecommit:*"
            ],
            "Resource": "*"
        }
    ]
}
EOF
}

output "git_ssh_access_key_id" {
  value = "${aws_iam_user_ssh_key.git_ssh_key.ssh_public_key_id}"
}
