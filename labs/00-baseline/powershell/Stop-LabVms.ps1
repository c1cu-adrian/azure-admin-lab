<#
.SYNOPSIS
  Deallocates every running VM in the subscription (stopped-from-inside-the-OS VMs still bill).
.EXAMPLE
  ./Stop-LabVms.ps1 -WhatIf
#>
#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param([string]$SubscriptionId)

$ErrorActionPreference = 'Stop'
if ($SubscriptionId) { Set-AzContext -Subscription $SubscriptionId | Out-Null }

Get-AzVM -Status | Where-Object { $_.PowerState -ne 'VM deallocated' } | ForEach-Object {
    if ($PSCmdlet.ShouldProcess("$($_.ResourceGroupName)/$($_.Name)", 'Deallocate')) {
        Stop-AzVM -ResourceGroupName $_.ResourceGroupName -Name $_.Name -Force | Out-Null
        Write-Host "Deallocated $($_.Name)"
    }
}
