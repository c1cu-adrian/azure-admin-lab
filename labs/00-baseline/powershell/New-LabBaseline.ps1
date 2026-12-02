<#
.SYNOPSIS
  Applies the Phase 0 sandbox baseline to one subscription: monthly budget + policy guardrails.
.DESCRIPTION
  Draft, not yet run. Use -WhatIf first. Policies default to DoNotEnforce (audit only);
  re-run with -EnforcementMode Default once you have confirmed behavior.
.EXAMPLE
  ./New-LabBaseline.ps1 -SubscriptionId <subscription-id> -AlertEmails '<alert-email>' -MonthlyBudget 100 -WhatIf
#>
#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SubscriptionId,
    [Parameter(Mandatory)][string[]]$AlertEmails,
    [decimal]$MonthlyBudget = 100,
    [string[]]$AllowedLocations = @('eastus2', 'centralus'),
    [string[]]$AllowedVmSizes = @('Standard_B1s', 'Standard_B1ms', 'Standard_B2s', 'Standard_B2ms'),
    [string[]]$RequiredResourceGroupTags = @('Owner', 'Purpose', 'Lab', 'AutoDelete'),
    [ValidateSet('Default', 'DoNotEnforce')][string]$EnforcementMode = 'DoNotEnforce'
)

$ErrorActionPreference = 'Stop'

# 1. Context check: never run against the wrong tenant or subscription.
$ctx = Set-AzContext -Subscription $SubscriptionId
Write-Host "Tenant:       $($ctx.Tenant.Id)"
Write-Host "Subscription: $($ctx.Subscription.Name) ($($ctx.Subscription.Id))"
$scope = "/subscriptions/$SubscriptionId"

# 2. Budget through the Cost Management REST API.
$start = (Get-Date -Day 1).ToString('yyyy-MM-dd') + 'T00:00:00Z'
$end = (Get-Date -Day 1).AddYears(2).ToString('yyyy-MM-dd') + 'T00:00:00Z'
$notifications = @{}
foreach ($t in 50, 80, 100) {
    $notifications["Actual_GreaterThan_${t}_Percent"] = @{
        enabled = $true; operator = 'GreaterThan'; threshold = $t
        thresholdType = 'Actual'; contactEmails = @($AlertEmails)
    }
}
$notifications['Forecasted_GreaterThan_100_Percent'] = @{
    enabled = $true; operator = 'GreaterThan'; threshold = 100
    thresholdType = 'Forecasted'; contactEmails = @($AlertEmails)
}
$body = @{
    properties = @{
        category = 'Cost'; amount = $MonthlyBudget; timeGrain = 'Monthly'
        timePeriod = @{ startDate = $start; endDate = $end }
        notifications = $notifications
    }
} | ConvertTo-Json -Depth 10

if ($PSCmdlet.ShouldProcess($scope, 'Create or update budget lab-monthly-budget')) {
    $r = Invoke-AzRestMethod -Method PUT -Payload $body `
        -Path "$scope/providers/Microsoft.Consumption/budgets/lab-monthly-budget?api-version=2023-05-01"
    if ($r.StatusCode -notin 200, 201) { throw "Budget call failed: $($r.StatusCode) $($r.Content)" }
    Write-Host 'Budget lab-monthly-budget applied.'
}

# 3. Policy assignments. Built-in definitions are looked up by display name.
function Get-BuiltInPolicy([string]$DisplayName) {
    $def = Get-AzPolicyDefinition -Builtin |
        Where-Object { ($_.DisplayName ?? $_.Properties.DisplayName) -eq $DisplayName } |
        Select-Object -First 1
    if (-not $def) { throw "Built-in policy not found: $DisplayName" }
    $def
}

function Set-LabPolicy([string]$Name, [string]$DisplayName, $Definition, [hashtable]$Parameters) {
    if (Get-AzPolicyAssignment -Name $Name -Scope $scope -ErrorAction SilentlyContinue) {
        Write-Host "Policy assignment $Name already exists. Skipping."
        return
    }
    if ($PSCmdlet.ShouldProcess($scope, "Assign policy $Name")) {
        New-AzPolicyAssignment -Name $Name -DisplayName $DisplayName -Scope $scope `
            -PolicyDefinition $Definition -PolicyParameterObject $Parameters `
            -EnforcementMode $EnforcementMode | Out-Null
        Write-Host "Assigned $Name ($EnforcementMode)."
    }
}

$locDef = Get-BuiltInPolicy 'Allowed locations'
$skuDef = Get-BuiltInPolicy 'Allowed virtual machine size SKUs'
$tagDef = Get-BuiltInPolicy 'Require a tag on resource groups'

Set-LabPolicy 'lab-allowed-locations' 'Lab: allowed locations' $locDef @{ listOfAllowedLocations = $AllowedLocations }
Set-LabPolicy 'lab-allowed-vm-sizes' 'Lab: allowed VM sizes' $skuDef @{ listOfAllowedSKUs = $AllowedVmSizes }
foreach ($tag in $RequiredResourceGroupTags) {
    Set-LabPolicy "lab-require-tag-$($tag.ToLower())" "Lab: require tag $tag on resource groups" $tagDef @{ tagName = $tag }
}

Write-Host 'Baseline complete. Next: create a test resource group and VM to confirm the policies behave.'
