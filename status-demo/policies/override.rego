package terraform

deny[reason] {
  contains(input.tfrun.workspace.name, "override")
  reason := "workspace name contains 'override': override the policy to continue"
}
