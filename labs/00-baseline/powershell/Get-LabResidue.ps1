<#
.SYNOPSIS
  Read-only report of what is still running or billing in the lab subscription.
.EXAMPLE
  ./Get-LabResidue.ps1 -SubscriptionId <subscription-id>
#>
#Requires -Version 7.0
[CmdletBinding()]
param([string]$SubscriptionId)

$ErrorActionPreference = 'Stop'
if ($SubscriptionId) { Set-AzContext -Subscription $SubscriptionId | Out-Null }
$ctx = Get-AzContext
Write-Host "Subscription: $($ctx.Subscription.Name) ($($ctx.Subscription.Id))"

Write-Host "`n== Resource groups =="
Get-AzResourceGroup | ForEach-Object {
    [pscustomobject]@{
        Name       = $_.ResourceGroupName
        Location   = $_.Location
        Purpose    = $_.Tags['Purpose']
        Lab        = $_.Tags['Lab']
        AutoDelete = $_.Tags['AutoDelete']
    }
} | Format-Table -AutoSize

Write-Host "`n== VMs not deallocated =="
Get-AzVM -Status | Where-Object { $_.PowerState -ne 'VM deallocated' } |
    Select-Object ResourceGroupName, Name, PowerState | Format-Table -AutoSize

Write-Host "`n== Typical always-on cost drivers =="
$costly = @(
    'Microsoft.Network/virtualNetworkGateways', 'Microsoft.Network/azureFirewalls',
    'Microsoft.Network/bastionHosts', 'Microsoft.Network/applicationGateways',
    'Microsoft.Network/natGateways', 'Microsoft.Network/publicIPAddresses',
    'Microsoft.RecoveryServices/vaults', 'Microsoft.OperationalInsights/workspaces'
)
Get-AzResource | Where-Object { $_.ResourceType -in $costly } |
    Select-Object ResourceGroupName, ResourceType, Name | Format-Table -AutoSize
