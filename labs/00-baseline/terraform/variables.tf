variable "subscription_id" {
  type        = string
  description = "Lab subscription ID. Never commit the real value; use terraform.tfvars (ignored)."
}

variable "alert_emails" {
  type        = list(string)
  description = "Recipients for budget alerts."
}

variable "monthly_budget" {
  type    = number
  default = 100
}

variable "budget_start_date" {
  type        = string
  description = "First day of a month, RFC 3339."
  default     = "2026-12-01T00:00:00Z"
}

variable "allowed_locations" {
  type    = list(string)
  default = ["eastus2", "centralus"]
}

variable "allowed_vm_sizes" {
  type    = list(string)
  default = ["Standard_B1s", "Standard_B1ms", "Standard_B2s", "Standard_B2ms"]
}

variable "required_rg_tags" {
  type    = list(string)
  default = ["Owner", "Purpose", "Lab", "AutoDelete"]
}

variable "enforce_policies" {
  type        = bool
  default     = false
  description = "false = audit only. Set true after confirming behavior."
}
