variable "release" { type = string }

resource "terraform_data" "server" {
  count            = 3
  input            = "server-${count.index}"
  triggers_replace = [var.release]
}

resource "terraform_data" "config" {
  input = "config-${var.release}"
}

resource "terraform_data" "legacy" {
  input = "legacy"
}
