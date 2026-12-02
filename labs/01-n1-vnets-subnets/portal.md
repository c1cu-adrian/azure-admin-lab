# Portal Steps

## 1. Resource group
- Resource groups > Create. Name `rg-lab-n1`, region East US 2.
- Tags tab: `Owner` = your alias, `Purpose` = `lab`, `Lab` = `n1`, `AutoDelete` = `true`.
- Try creating it once without tags to see the baseline policy respond (audit shows a compliance flag; enforce blocks it).

## 2. Hub VNet
- Virtual networks > Create. RG `rg-lab-n1`, name `vnet-hub`, region East US 2.
- IP addresses tab: remove the default range, add `10.250.0.0/22`.
- Add subnets: `snet-shared` `10.250.0.0/24`; `GatewaySubnet` `10.250.1.0/27`; `AzureFirewallSubnet` `10.250.1.64/26`.
- Leave Bastion, Firewall and DDoS off. Add the same four tags.

## 3. Spoke VNet
- Create `vnet-spoke1` with `10.250.4.0/22` and subnets `snet-app` `10.250.4.0/24`, `snet-data` `10.250.5.0/24`.

## 4. Public IP
- Public IP addresses > Create. Name `pip-lab-n1`, IPv4, SKU Standard, Static, tier Regional, no zone redundancy needed for the lab. Same tags.

## 5. Inspect
- Open each subnet and note the available addresses it reports. Compare with the reserved-5 rule.
- Open the VNet's Connected devices, DNS servers and Peerings blades. Nothing is connected yet.
- Use Network Watcher > Topology to view the resource group.

## 6. Break-it exercises
See the lab README.

## 7. Teardown
- Delete the resource group `rg-lab-n1` (type the name to confirm).
