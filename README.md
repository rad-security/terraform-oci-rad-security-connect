# terraform-oci-rad-security-connect

A Terraform module that establishes secure connectivity between your Oracle Cloud Infrastructure (OCI) tenancy and RAD Security's platform for cloud resource discovery and monitoring.

## Overview

This module provisions an OCI user, group, and read-only IAM policy at tenancy scope, generates an RSA API signing keypair locally, uploads the public key to OCI as an API key, and registers the credentials with RAD Security's platform.

Unlike the AWS, GCP, and Azure modules, OCI does not currently support credential-less federation through Steampipe (the data collector RAD uses for OCI). The customer's RSA private key is therefore transmitted to RAD Security at registration time and stored in AWS Secrets Manager (KMS-encrypted). RAD Security never exposes the private key after registration; only the secret ARN is referenced thereafter.

## Installation

```hcl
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
  // Your Oracle Cloud Infrastructure provider configuration here
}

provider "rad-security" {
  access_key_id = "YOUR_RAD_ACCESS_KEY_ID"
  secret_key    = "YOUR_RAD_SECRET_KEY"
}
```

## Usage

```hcl
module "rad_security_connect" {
  source       = "rad-security/rad-security-connect/oci"
  tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaa..."
  region       = "us-ashburn-1"
}
```

Once applied, RAD Security will start synchronizing your OCI resources.

## How It Works

1. Generates an RSA 2048 keypair in-memory using the `tls` provider.
2. Creates an `oci_identity_user` named `rad-security-connect` at the tenancy root.
3. Creates an `oci_identity_group`, adds the user to it, and attaches an `oci_identity_policy` granting `read all-resources in tenancy`.
4. Uploads the public key to OCI as an API key on the user, returning a fingerprint.
5. Calls `rad-security_oci_register` with the tenancy OCID, user OCID, fingerprint, region, and private key (PEM). RAD stores the private key in AWS Secrets Manager and persists the rest in its database.

## Security

- **Terraform state contains the private key.** The `tls_private_key` resource keeps the PEM in state. Use an encrypted remote backend (S3+KMS, Terraform Cloud, etc.) — do not commit local state.
- **Least privilege.** Override `policy_statements` if you want to scope access to a specific compartment or resource family instead of `all-resources in tenancy`.
- **Rotation.** Re-running `terraform apply` with the `tls_private_key` resource tainted (or wrapped in a `time_rotating`) will mint a new key and re-register. There is no automated rotation today.

## Configuration Options

### Required Parameters

| Parameter | Description |
|-----------|-------------|
| `tenancy_ocid` | OCI tenancy OCID where the IAM resources are created. |
| `region` | OCI home region used to sign API calls (e.g. `us-ashburn-1`). |

### Optional Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `user_name` | Name of the OCI user RAD authenticates as. | `rad-security-connect` |
| `group_name` | Name of the OCI group the user is added to. | `rad-security-connect` |
| `policy_name` | Name of the IAM policy granting access. | `rad-security-connect` |
| `policy_statements` | Policy statements granting RAD read access. | `["Allow group rad-security-connect to read all-resources in tenancy"]` |

## License

Apache 2 Licensed. See [LICENSE](LICENSE) for full details.
