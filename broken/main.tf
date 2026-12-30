resource "terraform_data" "this" {
  triggers_replace = timestamp()
  provisioner "local-exec" { command = "sleep 5" }
}
resource "terraform_data" "fail" {
  lifecycle {
    precondition {
      condition     = false
      error_message = "Intentional plan failure."
    }
  }
}
