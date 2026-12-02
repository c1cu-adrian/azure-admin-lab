// Phase 0 sandbox baseline at subscription scope. Draft, not yet run.
// Preview:  az deployment sub what-if --location eastus2 --template-file main.bicep --parameters main.local.bicepparam
// Deploy:   az deployment sub create  --location eastus2 --template-file main.bicep --parameters main.local.bicepparam
targetScope = 'subscription'

param alertEmails array
param monthlyBudget int = 100
@description('First day of a month, RFC 3339')
param budgetStartDate string = '2026-12-01T00:00:00Z'
param budgetEndDate string = '2028-12-01T00:00:00Z'
param allowedLocations array = [
  'eastus2'
  'centralus'
]
param allowedVmSizes array = [
  'Standard_B1s'
  'Standard_B1ms'
  'Standard_B2s'
  'Standard_B2ms'
]
param requiredResourceGroupTags array = [
  'Owner'
  'Purpose'
  'Lab'
  'AutoDelete'
]
@description('false = audit only. Set true after confirming behavior.')
param enforcePolicies bool = false

var mode = enforcePolicies ? 'Default' : 'DoNotEnforce'

// Built-in policy definition IDs. Verify with: az policy definition list --query "[?displayName=='Allowed locations'].name"
var allowedLocationsDefId = 'e56962a6-4747-49cd-b67b-bf8b01975c4c'
var allowedVmSkusDefId = 'cccc23c7-8427-4f53-ad12-b6a63eb452b3'
var requireRgTagDefId = '96670d01-0a4d-4649-9c89-2d3abc0a5025'

resource budget 'Microsoft.Consumption/budgets@2023-05-01' = {
  name: 'lab-monthly-budget'
  properties: {
    category: 'Cost'
    amount: monthlyBudget
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
      endDate: budgetEndDate
    }
    notifications: {
      Actual_GreaterThan_50_Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 50
        thresholdType: 'Actual'
        contactEmails: alertEmails
      }
      Actual_GreaterThan_80_Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: alertEmails
      }
      Actual_GreaterThan_100_Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Actual'
        contactEmails: alertEmails
      }
      Forecasted_GreaterThan_100_Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: alertEmails
      }
    }
  }
}

resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: 'lab-allowed-locations'
  properties: {
    displayName: 'Lab: allowed locations'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', allowedLocationsDefId)
    enforcementMode: mode
    parameters: {
      listOfAllowedLocations: { value: allowedLocations }
    }
  }
}

resource allowedVmSizesAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: 'lab-allowed-vm-sizes'
  properties: {
    displayName: 'Lab: allowed VM sizes'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', allowedVmSkusDefId)
    enforcementMode: mode
    parameters: {
      listOfAllowedSKUs: { value: allowedVmSizes }
    }
  }
}

resource requireTagAssignments 'Microsoft.Authorization/policyAssignments@2022-06-01' = [for tag in requiredResourceGroupTags: {
  name: 'lab-require-tag-${toLower(tag)}'
  properties: {
    displayName: 'Lab: require tag ${tag} on resource groups'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', requireRgTagDefId)
    enforcementMode: mode
    parameters: {
      tagName: { value: tag }
    }
  }
}]
