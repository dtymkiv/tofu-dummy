resource "terraform_data" "keep" {
  input = "v1"
}

resource "terraform_data" "to_update" {
  input = "v2"
}

resource "terraform_data" "slow" {
  provisioner "local-exec" {
    command = "sleep 25"
  }
}

resource "terraform_data" "added" {
  count = 3
}

output "updated_value" {
  value = terraform_data.to_update.output
}

# retrigger
# retrigger 2
