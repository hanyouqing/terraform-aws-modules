# Path segment is "dev" (infra-cli -e dev). Keep locals.environment stable if state already exists.
locals {
  environment = "dev"
  project     = "acme"
}
