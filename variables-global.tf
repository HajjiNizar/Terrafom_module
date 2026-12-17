variable "location" {
  type        = string
  description = "Azure region where to deploy"
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription where to deploy"
  default     = "ba292887-6be9-44fc-bae4-29cb4b0ca6a1" # Default Subscription is ISSC CMP Unit Tests (ISSC7) - ba292887-6be9-44fc-bae4-29cb4b0ca6a1
}