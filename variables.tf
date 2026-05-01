variable "region" {
  type        = string
  description = "OCI home region (e.g. us-ashburn-1). Required because RAD Security signs API calls against this region."
}

variable "tenancy_ocid" {
  type        = string
  description = "OCI tenancy OCID (e.g. ocid1.tenancy.oc1..aaaa...). The IAM user, group, and policy are created at tenancy scope."
}

variable "user_name" {
  type        = string
  default     = "rad-security-connect"
  description = "Name for the OCI user that RAD Security will authenticate as."
}

variable "group_name" {
  type        = string
  default     = "rad-security-connect"
  description = "Name for the OCI group the user is added to. The IAM policy is attached to this group."
}

variable "policy_name" {
  type        = string
  default     = "rad-security-connect"
  description = "Name for the IAM policy granting read-only access to the tenancy."
}

variable "policy_statements" {
  type = list(string)
  default = [
    "Allow group rad-security-connect to read all-resources in tenancy",
  ]
  description = "IAM policy statements granting RAD Security read access. Override to scope down to specific compartments or resource families."
}
