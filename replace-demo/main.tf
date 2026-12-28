# Replaced resources demo. No providers, nothing real is created.
module "app" {
  source  = "./app"
  release = "v2"
}

# expected: 8 to add, 1 to change, 4 to destroy, 3 to replace
