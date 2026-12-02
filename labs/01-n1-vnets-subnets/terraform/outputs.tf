output "subnet_prefixes" {
  value = { for k, s in azurerm_subnet.subnet : k => s.address_prefixes }
}

output "public_ip_sku" {
  value = azurerm_public_ip.lab.sku
}
