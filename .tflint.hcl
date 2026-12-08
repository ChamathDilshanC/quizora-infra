# TFLint configuration.
# Author: ChamathDilshanC | Created: 2026-12-09 | Last Modified: 2026-12-09
config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.50.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}
