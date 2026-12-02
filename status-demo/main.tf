# Status demo for the PR comment: each workspace sets these variables to end in one status.
variable "fail" {
  type    = bool
  default = false
}

variable "plan_sleep" {
  type    = number
  default = 0
}

variable "apply_sleep" {
  type    = number
  default = 0
}

data "external" "plan_sleep" {
  count   = var.plan_sleep > 0 ? 1 : 0
  program = ["sh", "-c", "sleep ${var.plan_sleep}; echo '{}'"]
}

resource "terraform_data" "demo" {
  input = "v4-41351-multi-2"

  provisioner "local-exec" {
    command = "sleep ${var.apply_sleep}"
  }

  lifecycle {
    precondition {
      condition     = !var.fail
      error_message = "Fails on purpose to show a failed run."
    }
  }
}

resource "terraform_data" "extra" {
  input = "added by the PR-41351"
}

output "demo_input" {
  value = terraform_data.demo.input
}
