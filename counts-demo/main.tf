# Change-count demo, base state.
# PR changes: 5 create, 4 update in place, 3 replace, 2 delete.

resource "terraform_data" "upd" {
  count = 4
  input = "v1"
}

resource "terraform_data" "rep" {
  count            = 3
  triggers_replace = "a"
}

resource "terraform_data" "del" {
  count = 2
}

resource "terraform_data" "keep" {}
