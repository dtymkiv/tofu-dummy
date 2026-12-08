# 12 large outputs and no resource changes. Each value is 40 lines of ~950 chars (~39 KB),
# so the full comment exceeds GitHub's 256 KiB limit and the render falls back to 5 rows.

locals {
  big = [
    for i in range(40) : join("", [for j in range(95) : format("l%02d-c%03d-", i, j)])
  ]
}

output "big_01" { value = local.big }
output "big_02" { value = local.big }
output "big_03" { value = local.big }
output "big_04" { value = local.big }
output "big_05" { value = local.big }
output "big_06" { value = local.big }
output "big_07" { value = local.big }
output "big_08" { value = local.big }
output "big_09" { value = local.big }
output "big_10" { value = local.big }
output "big_11" { value = local.big }
output "big_12" { value = local.big }
