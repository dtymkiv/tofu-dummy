package terraform

deny[reason] {
  input.tfplan
  reason := "soft-mandatory policy always denies"
}
