# Change-count demo, PR state (rev 2).
# Against base: 5 create, 4 update in place, 3 replace, 2 delete.

resource "terraform_data" "upd" {
  count = 4
  input = "v2" # in-place update
}

resource "terraform_data" "rep" {
  count            = 3
  triggers_replace = "b" # forces replacement
}

# terraform_data.del removed: 2 deletes

resource "terraform_data" "keep" {}

resource "terraform_data" "new" {
  count = 5
}
