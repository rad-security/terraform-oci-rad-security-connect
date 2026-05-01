terraform {
  required_version = ">= 1.0.8"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 5.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0"
    }
    rad-security = {
      source  = "rad-security/rad-security"
      version = ">= 1.1.8"
    }
  }
}
