package terraform

deny[reason] {
  input.tfplan
  reason := "hard-mandatory policy always denies"
}
