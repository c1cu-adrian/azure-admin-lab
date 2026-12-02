<#
.SYNOPSIS
  Lab N1: two VNets with subnets and a Standard public IP, using the Az module.
.DESCRIPTION
  Draft, not yet run. Requires the Phase 0 baseline tags. Use -WhatIf first.
.EXAMPLE
  ./New-LabN1.ps1 -SubscriptionId <subscription-id> -Owner <alias> -WhatIf
#>
#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SubscriptionId,
    [Parameter(Mandatory)][string]$Owner,
    [string]$ResourceGroupName = 'rg-lab-n1',
    [string]$Location = 'eastus2'
)

$ErrorActionPreference = 'Stop'
$ctx = Set-AzContext -Subscription $SubscriptionId
Write-Host "Tenant: $($ctx.Tenant.Id)  Subscription: $($ctx.Subscription.Name)"

$tags = @{ Owner = $Owner; Purpose = 'lab'; Lab = 'n1'; AutoDelete = 'true' }

if ($PSCmdlet.ShouldProcess($ResourceGroupName, 'Create resource group, VNets, subnets and public IP')) {
    New-AzResourceGroup -Name $ResourceGroupName -Location $Location -Tag $tags | Out-Null

    # Hub
    $hubSubnets = @(
        New-AzVirtualNetworkSubnetConfig -Name 'snet-shared' -AddressPrefix '10.250.0.0/24'
        New-AzVirtualNetworkSubnetConfig -Name 'GatewaySubnet' -AddressPrefix '10.250.1.0/27'
        New-AzVirtualNetworkSubnetConfig -Name 'AzureFirewallSubnet' -AddressPrefix '10.250.1.64/26'
    )
    New-AzVirtualNetwork -Name 'vnet-hub' -ResourceGroupName $ResourceGroupName -Location $Location `
        -AddressPrefix '10.250.0.0/22' -Subnet $hubSubnets -Tag $tags | Out-Null

    # Spoke
    $spokeSubnets = @(
        New-AzVirtualNetworkSubnetConfig -Name 'snet-app' -AddressPrefix '10.250.4.0/24'
        New-AzVirtualNetworkSubnetConfig -Name 'snet-data' -AddressPrefix '10.250.5.0/24'
    )
    New-AzVirtualNetwork -Name 'vnet-spoke1' -ResourceGroupName $ResourceGroupName -Location $Location `
        -AddressPrefix '10.250.4.0/22' -Subnet $spokeSubnets -Tag $tags | Out-Null

    # Public IP
    New-AzPublicIpAddress -Name 'pip-lab-n1' -ResourceGroupName $ResourceGroupName -Location $Location `
        -Sku Standard -AllocationMethod Static -IpAddressVersion IPv4 -Tag $tags | Out-Null
}

# Verify (skipped under -WhatIf because nothing exists yet)
if (-not $WhatIfPreference) {
    Get-AzVirtualNetwork -ResourceGroupName $ResourceGroupName | ForEach-Object {
        $vnet = $_
        $vnet.Subnets | Select-Object @{n = 'VNet'; e = { $vnet.Name } }, Name, @{n = 'Prefix'; e = { $_.AddressPrefix -join ',' } }
    } | Format-Table -AutoSize
    Get-AzPublicIpAddress -ResourceGroupName $ResourceGroupName |
        Select-Object Name, @{n = 'Sku'; e = { $_.Sku.Name } }, PublicIpAllocationMethod | Format-Table -AutoSize
}

# Exercise 4 (add address space and a subnet) - run on its own after the build:
#   $v = Get-AzVirtualNetwork -Name vnet-spoke1 -ResourceGroupName rg-lab-n1
#   $v.AddressSpace.AddressPrefixes.Add('10.251.0.0/24')
#   Add-AzVirtualNetworkSubnetConfig -Name snet-extra -AddressPrefix '10.251.0.0/26' -VirtualNetwork $v | Out-Null
#   $v | Set-AzVirtualNetwork
