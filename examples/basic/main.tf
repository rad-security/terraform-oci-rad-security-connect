terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 5.0.0"
    }
    rad-security = {
      source  = "rad-security/rad-security"
      version = ">= 1.1.6"
    }
  }
}

provider "oci" {
  region = var.region
}

provider "rad-security" {
  access_key_id = var.rad_access_key_id
  secret_key    = var.rad_secret_key
}

variable "tenancy_ocid" {
  type = string
}

variable "region" {
  type    = string
  default = "us-ashburn-1"
}

variable "rad_access_key_id" {
  type      = string
  sensitive = true
}

variable "rad_secret_key" {
  type      = string
  sensitive = true
}

module "rad_security_connect" {
  source       = "../.."
  tenancy_ocid = var.tenancy_ocid
  region       = var.region
}
