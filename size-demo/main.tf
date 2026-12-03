# SCALRCORE-41352: 3,000 unchanged resources whose addresses alone outgrow the GitHub comment
# limit, and a few resources the pull request updates.
locals {
  kept = toset([for i in range(3000) : format("kept-resource-with-a-deliberately-long-key-so-addresses-outgrow-the-limit-%04d", i)])
}

resource "terraform_data" "kept" {
  for_each = local.kept
  input    = each.key
}

resource "terraform_data" "updated" {
  count = 8
  input = "v1"
}
