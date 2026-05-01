resource "tls_private_key" "rad_security" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "oci_identity_user" "rad_security" {
  compartment_id = local.tenancy_ocid
  name           = var.user_name
  description    = "User for RAD Security to read tenancy resources"
  # Required by tenancies using Identity Domains (IDCS). Synthetic
  # non-deliverable address — this user is API-only and never receives mail.
  email = "noreply@rad.security"
}

resource "oci_identity_group" "rad_security" {
  compartment_id = local.tenancy_ocid
  name           = var.group_name
  description    = "Group for RAD Security read-only access"
}

resource "oci_identity_user_group_membership" "rad_security" {
  user_id  = oci_identity_user.rad_security.id
  group_id = oci_identity_group.rad_security.id
}

resource "oci_identity_api_key" "rad_security" {
  user_id   = oci_identity_user.rad_security.id
  key_value = tls_private_key.rad_security.public_key_pem
}

resource "oci_identity_policy" "rad_security" {
  compartment_id = local.tenancy_ocid
  name           = var.policy_name
  description    = "Read-only access for RAD Security"
  statements     = var.policy_statements
}

resource "rad-security_oci_register" "this" {
  depends_on = [
    oci_identity_user_group_membership.rad_security,
    oci_identity_api_key.rad_security,
    oci_identity_policy.rad_security,
  ]

  tenancy_ocid = local.tenancy_ocid
  user_ocid    = oci_identity_user.rad_security.id
  fingerprint  = oci_identity_api_key.rad_security.fingerprint
  region       = var.region
  private_key  = tls_private_key.rad_security.private_key_pem
}
