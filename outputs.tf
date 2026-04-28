output "tenancy_ocid" {
  value       = local.tenancy_ocid
  description = "OCI tenancy OCID registered with RAD Security."
}

output "user_ocid" {
  value       = oci_identity_user.rad_security.id
  description = "OCID of the OCI user RAD Security authenticates as."
}

output "fingerprint" {
  value       = oci_identity_api_key.rad_security.fingerprint
  description = "Fingerprint of the API signing key registered with RAD Security."
}
