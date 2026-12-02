<#
.SYNOPSIS
  Turns on nightly auto-shutdown for one VM (same setting as the portal's Auto-shutdown blade).
.EXAMPLE
  ./Set-LabVmAutoShutdown.ps1 -ResourceGroupName rg-lab-n1 -VmName vm-test01
#>
#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$ResourceGroupName,
    [Parameter(Mandatory)][string]$VmName,
    [string]$Time = '2300',
    [string]$TimeZoneId = 'Eastern Standard Time'
)

$ErrorActionPreference = 'Stop'
$vm = Get-AzVM -ResourceGroupName $ResourceGroupName -Name $VmName

$properties = @{
    status               = 'Enabled'
    taskType             = 'ComputeVmShutdownTask'
    dailyRecurrence      = @{ time = $Time }
    timeZoneId           = $TimeZoneId
    notificationSettings = @{ status = 'Disabled'; timeInMinutes = 30 }
    targetResourceId     = $vm.Id
}

if ($PSCmdlet.ShouldProcess($VmName, "Enable auto-shutdown at $Time $TimeZoneId")) {
    New-AzResource -ResourceType 'Microsoft.DevTestLab/schedules' `
        -ResourceName "shutdown-computevm-$VmName" `
        -ResourceGroupName $ResourceGroupName -Location $vm.Location `
        -ApiVersion '2018-09-15' -Properties $properties -Force | Out-Null
    Write-Host "Auto-shutdown enabled for $VmName."
}
