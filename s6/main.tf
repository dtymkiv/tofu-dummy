# Scenario 6 fixture: every listed value is near the 1024-character cap of the PR comment.
locals {
  pad  = join("", [for j in range(100) : "abcdefghij"])
  keys = toset([for i in range(20) : format("%02d-%s", i, local.pad)])
}

resource "random_pet" "replace" {
  for_each = local.keys
  prefix   = "r${local.pad}"
  keepers  = { v = "v1" }
}

resource "random_pet" "delete" {
  for_each = local.keys
  prefix   = "d${local.pad}"
}

resource "terraform_data" "update" {
  for_each = local.keys
  input    = "v1"
}

output "instances" {
  value = [for i in range(100) : { name = "web-${i}", ami = "ami-v1", size = "t3.micro" }]
}

output "fleet" {
  value = [for i in range(100) : { name = "node-${i}", ami = "ami-v1" }]
}

# Gate: the addresses alone (~310 KB) outgrow GitHub's 262,144-byte comment limit.
resource "terraform_data" "gate" {
  for_each = toset([for i in range(300) : format("%03d-%s", i, local.pad)])
  input    = "v1"
}
