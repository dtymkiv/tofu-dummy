# SCALRCORE-41352: 3,000 unchanged resources whose addresses alone outgrow the GitHub comment
# limit, and a few resources the pull request updates.
locals {
  kept = toset(flatten([for a in range(30) : [for b in range(100) : format("kept-resource-with-a-deliberately-long-key-so-addresses-outgrow-the-limit-%02d%02d", a, b)]]))
}

resource "terraform_data" "kept" {
  for_each = local.kept
  input    = each.key
}

resource "terraform_data" "updated" {
  count = 1000
  input = "v3"
}
