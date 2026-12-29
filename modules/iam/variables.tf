
variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "trust_policy" {
  description = "JSON trust policy defining who can assume the role"
  type        = string
}

variable "policy_name" {
  description = "Name of the IAM permissions policy"
  type        = string
  default = null
}

variable "policy_document" {
  description = "JSON permissions policy defining allowed actions"
  type        = string
  default = null
}

variable "managed_policy_arns" {
  description = "List of AWS-managed or existing IAM policy ARNs to attach"
  type        = list(string)
  default     = []
}