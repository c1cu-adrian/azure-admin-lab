locals {
  scope             = "/subscriptions/${var.subscription_id}"
  budget_thresholds = [50, 80, 100]
}

# Built-in policy definitions, looked up by display name.
data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "allowed_vm_sizes" {
  display_name = "Allowed virtual machine size SKUs"
}

data "azurerm_policy_definition" "require_rg_tag" {
  display_name = "Require a tag on resource groups"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "lab-allowed-locations"
  display_name         = "Lab: allowed locations"
  subscription_id      = local.scope
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  enforce              = var.enforce_policies
  parameters = jsonencode({
    listOfAllowedLocations = { value = var.allowed_locations }
  })
}

resource "azurerm_subscription_policy_assignment" "allowed_vm_sizes" {
  name                 = "lab-allowed-vm-sizes"
  display_name         = "Lab: allowed VM sizes"
  subscription_id      = local.scope
  policy_definition_id = data.azurerm_policy_definition.allowed_vm_sizes.id
  enforce              = var.enforce_policies
  parameters = jsonencode({
    listOfAllowedSKUs = { value = var.allowed_vm_sizes }
  })
}

resource "azurerm_subscription_policy_assignment" "require_rg_tag" {
  for_each             = toset(var.required_rg_tags)
  name                 = "lab-require-tag-${lower(each.value)}"
  display_name         = "Lab: require tag ${each.value} on resource groups"
  subscription_id      = local.scope
  policy_definition_id = data.azurerm_policy_definition.require_rg_tag.id
  enforce              = var.enforce_policies
  parameters = jsonencode({
    tagName = { value = each.value }
  })
}

resource "azurerm_consumption_budget_subscription" "lab" {
  name            = "lab-monthly-budget"
  subscription_id = local.scope
  amount          = var.monthly_budget
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  dynamic "notification" {
    for_each = local.budget_thresholds
    content {
      enabled        = true
      threshold      = notification.value
      operator       = "GreaterThan"
      threshold_type = "Actual"
      contact_emails = var.alert_emails
    }
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.alert_emails
  }
}
