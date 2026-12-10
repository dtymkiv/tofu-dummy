resource "terraform_data" "keep" {
  input = "v1"
}

resource "terraform_data" "to_update" {
  input = "v1"
}

resource "terraform_data" "to_delete" {
  count = 2
}
