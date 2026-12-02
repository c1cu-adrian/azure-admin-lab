output "budget_name" {
  value = azurerm_consumption_budget_subscription.lab.name
}

output "policy_assignments" {
  value = concat(
    [azurerm_subscription_policy_assignment.allowed_locations.name],
    [azurerm_subscription_policy_assignment.allowed_vm_sizes.name],
    [for a in azurerm_subscription_policy_assignment.require_rg_tag : a.name]
  )
}
