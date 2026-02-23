- how to manage AWS ElastiCache with Terraform

Build the Variables file based on the region you wish to deploy to
defaults:
Env = AWS account unless Prod where account or target pod MUST be specified
auth_token generated and stored in consul 


Run terraform plan and terraform apply in your terminal.

$ terraform plan
# ...
Plan: 10 to add, 0 to change, 0 to destroy.
You should see output similar to the following in your terminal output:

$ terraform apply
# ...
Apply complete! Resources: 10 added, 0 changed, 0 destroyed.

The state of your infrastructure has been saved to the path
below. This state is required to modify and destroy your
infrastructure, so keep it safe. To inspect the complete state
use the `terraform show` command.

State path:

Outputs:


Outputs:

id = sym-mt-ause1-cache
port = 6379
security_group_id = sg-001e91dc279e71
