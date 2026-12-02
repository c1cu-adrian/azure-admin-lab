<#
.SYNOPSIS
  Deletes lab resource groups, but only those tagged AutoDelete=true.
.EXAMPLE
  ./Remove-LabResourceGroup.ps1 -Name rg-lab-n1 -WhatIf
  ./Remove-LabResourceGroup.ps1 -All
#>
#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'One')]
param(
    [Parameter(Mandatory, ParameterSetName = 'One')][string]$Name,
    [Parameter(Mandatory, ParameterSetName = 'All')][switch]$All,
    [string]$SubscriptionId
)

$ErrorActionPreference = 'Stop'
if ($SubscriptionId) { Set-AzContext -Subscription $SubscriptionId | Out-Null }

$groups = if ($All) { Get-AzResourceGroup } else { Get-AzResourceGroup -Name $Name }
foreach ($rg in $groups) {
    if ($rg.Tags -and $rg.Tags['AutoDelete'] -eq 'true') {
        if ($PSCmdlet.ShouldProcess($rg.ResourceGroupName, 'Delete resource group')) {
            Remove-AzResourceGroup -Name $rg.ResourceGroupName -Force | Out-Null
            Write-Host "Deleted $($rg.ResourceGroupName)"
        }
    }
    else {
        Write-Host "Skipping $($rg.ResourceGroupName): not tagged AutoDelete=true"
    }
}
