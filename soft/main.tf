resource "terraform_data" "this" {
  triggers_replace = timestamp()
  provisioner "local-exec" { command = "sleep 100" }
}
