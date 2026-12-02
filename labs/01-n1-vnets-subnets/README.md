# Lab N1 - VNets, Subnets and Public IPs

**Exam domain:** Implement and Manage Virtual Networking (priority 1 gap)
**Estimated time:** 2 to 4 hours (one session in the portal, then each code version)
**Cost note:** VNets and subnets are free. A Standard static public IP bills hourly (cents per day). Delete the resource group at the end of the session.

> **Status: draft, not yet run.** Preview with `-WhatIf`, `terraform plan` or `what-if` before applying. Requires the Phase 0 baseline: the resource group must carry the `Owner`, `Purpose`, `Lab` and `AutoDelete` tags or the tag policy will flag or block it.

## Objective
Build a small, planned address space and understand how Azure treats it:

| Item | Lab value (example, lab-only) |
|---|---|
| Region | `eastus2` |
| VNet `vnet-hub` | `10.250.0.0/22` |
| Hub subnets | `snet-shared` `10.250.0.0/24`, `GatewaySubnet` `10.250.1.0/27`, `AzureFirewallSubnet` `10.250.1.64/26` |
| VNet `vnet-spoke1` | `10.250.4.0/22` |
| Spoke subnets | `snet-app` `10.250.4.0/24`, `snet-data` `10.250.5.0/24` |
| Public IP `pip-lab-n1` | Standard SKU, static, IPv4 |

These ranges are lab-only and must not overlap anything in a corporate network. Keep them out of any real network documentation. The hub layout previews the Phase 4 hybrid build (gateway and firewall subnets are created empty here; do not deploy the gateway or firewall in this lab).

## Concepts to be able to explain
- Azure reserves **5 addresses** in every subnet (network, gateway, 2 DNS, broadcast), so a /29 gives 3 usable addresses.
- A subnet is a slice of its VNet's address space; subnets within a VNet cannot overlap, and VNets that you peer cannot overlap.
- Special subnet names are required for some services: `GatewaySubnet`, `AzureFirewallSubnet`, `AzureBastionSubnet`.
- Address space can be added to a VNet later; shrinking or changing space that is in use is blocked.
- Public IP **Basic vs Standard**: Standard is static, secure by default (closed until an NSG allows traffic) and zone-aware. Check the current Basic SKU retirement status before relying on it.
- DNS: default Azure-provided DNS vs custom DNS servers on the VNet.
- A resource in a VNet cannot be moved between VNets; plan before you build.

## Steps
1. **Portal** - `portal.md`
2. **Azure PowerShell** - `powershell/New-LabN1.ps1`
3. **Terraform** - `terraform/`
4. **Bicep** - `bicep/`

Do the portal version first, delete the resource group, then rebuild with code. Use one code version at a time on the same resource group name.

## Break-it exercises (do these, they are exam-style)
1. Add a subnet that overlaps `snet-shared`. Read the error.
2. Create a /29 subnet and count the usable addresses.
3. Try to rename `GatewaySubnet` or add a VM to it. Note what is blocked.
4. Add a second address space to `vnet-spoke1` and carve a new subnet from it.
5. Try to peer `vnet-hub` to a VNet with an overlapping range (do not complete it; just see the validation).
6. Associate the public IP with a resource, then try to delete the IP. Note what Azure says.

## Verification
- [ ] `Get-AzVirtualNetwork -ResourceGroupName rg-lab-n1` shows 2 VNets and 5 subnets
- [ ] Public IP shows SKU Standard, allocation Static
- [ ] Resource group has the four required tags
- [ ] You can state the usable address count for each subnet without a calculator
- [ ] `../00-baseline/powershell/Get-LabResidue.ps1` shows nothing left after teardown

## Teardown
`Remove-AzResourceGroup -Name rg-lab-n1 -Force` (or `terraform destroy`, or `az group delete -n rg-lab-n1 --yes`). The group is tagged `AutoDelete=true`, so `Remove-LabResourceGroup.ps1` also works.

## What I got wrong / lessons learned
_(fill in after running)_
