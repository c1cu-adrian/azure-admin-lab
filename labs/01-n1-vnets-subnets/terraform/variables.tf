variable "subscription_id" {
  type        = string
  description = "Lab subscription ID. Never commit the real value."
}

variable "owner" {
  type        = string
  description = "Value for the Owner tag."
}

variable "location" {
  type    = string
  default = "eastus2"
}

variable "resource_group_name" {
  type    = string
  default = "rg-lab-n1"
}

variable "vnets" {
  description = "VNets and their subnets (lab-only example ranges)."
  type = map(object({
    address_space = list(string)
    subnets       = map(string)
  }))
  default = {
    "vnet-hub" = {
      address_space = ["10.250.0.0/22"]
      subnets = {
        "snet-shared"         = "10.250.0.0/24"
        "GatewaySubnet"       = "10.250.1.0/27"
        "AzureFirewallSubnet" = "10.250.1.64/26"
      }
    }
    "vnet-spoke1" = {
      address_space = ["10.250.4.0/22"]
      subnets = {
        "snet-app"  = "10.250.4.0/24"
        "snet-data" = "10.250.5.0/24"
      }
    }
  }
}
