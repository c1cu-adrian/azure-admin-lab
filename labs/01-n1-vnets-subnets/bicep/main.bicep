// Lab N1 at resource-group scope. Draft, not yet run.
// Create the group first (tags satisfy the Phase 0 policy):
//   az group create -n rg-lab-n1 -l eastus2 --tags Owner=<alias> Purpose=lab Lab=n1 AutoDelete=true
// Preview:  az deployment group what-if --resource-group rg-lab-n1 --template-file main.bicep --parameters owner=<alias>
// Deploy:   az deployment group create  --resource-group rg-lab-n1 --template-file main.bicep --parameters owner=<alias>
targetScope = 'resourceGroup'

param owner string
param location string = resourceGroup().location

var tags = {
  Owner: owner
  Purpose: 'lab'
  Lab: 'n1'
  AutoDelete: 'true'
}

var vnets = [
  {
    name: 'vnet-hub'
    addressSpace: ['10.250.0.0/22']
    subnets: [
      { name: 'snet-shared', prefix: '10.250.0.0/24' }
      { name: 'GatewaySubnet', prefix: '10.250.1.0/27' }
      { name: 'AzureFirewallSubnet', prefix: '10.250.1.64/26' }
    ]
  }
  {
    name: 'vnet-spoke1'
    addressSpace: ['10.250.4.0/22']
    subnets: [
      { name: 'snet-app', prefix: '10.250.4.0/24' }
      { name: 'snet-data', prefix: '10.250.5.0/24' }
    ]
  }
]

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = [for v in vnets: {
  name: v.name
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: v.addressSpace
    }
    subnets: [for s in v.subnets: {
      name: s.name
      properties: {
        addressPrefix: s.prefix
      }
    }]
  }
}]

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: 'pip-lab-n1'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

output vnetIds array = [for (v, i) in vnets: vnet[i].id]
