terraform {
  required_version = ">= 1.6.0"

  required_providers {
    railway = {
      source  = "terraform-community-providers/railway"
      version = "~> 0.5.0"
    }
  }
}

# El token se lee automaticamente desde la variable de entorno RAILWAY_TOKEN
# (Nunca se almacena en el repositorio ni en archivos .tf)
provider "railway" {}
