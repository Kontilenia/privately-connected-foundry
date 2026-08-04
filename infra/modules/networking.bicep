@description('Azure region for regional resources.')
param location string = 'swedencentral'

@description('Name of the virtual network.')
param virtualNetworks_vnet_name string

@description('Name of the NAT gateway public IP (StandardV2).')
param publicIPAddresses_nat_pip_name string

@description('Name of the standalone public IP.')
param publicIPAddresses_nat_public_ip_name string

@description('Name of the NAT gateway.')
param natGateways_foundry_nat_gateway_name string

resource publicIPAddresses_nat_public_ip_name_resource 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  name: publicIPAddresses_nat_public_ip_name
  location: location
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '1'
    '3'
    '2'
  ]
  properties: {
    ipAddress: '4.166.119.20'
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
    idleTimeoutInMinutes: 4
    ipTags: [
      {
        ipTagType: 'FirstPartyUsage'
        tag: '/Unprivileged'
      }
    ]
    ddosSettings: {
      protectionMode: 'Disabled'
    }
  }
}

resource publicIPAddresses_nat_pip_name_resource 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  name: publicIPAddresses_nat_pip_name
  location: location
  sku: {
    name: 'StandardV2'
    tier: 'Regional'
  }
  properties: {
    ipAddress: '135.116.152.104'
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
    idleTimeoutInMinutes: 4
    ipTags: []
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
  }
}

resource natGateways_foundry_nat_gateway_name_resource 'Microsoft.Network/natGateways@2025-07-01' = {
  name: natGateways_foundry_nat_gateway_name
  location: location
  sku: {
    name: 'StandardV2'
    #disable-next-line BCP037
    tier: 'Regional'
  }
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: publicIPAddresses_nat_pip_name_resource.id
      }
    ]
    nat64: 'Disabled'
  }
}

resource virtualNetworks_vnet_name_resource 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  name: virtualNetworks_vnet_name
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.0.0.0/24'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefixes: [
            '10.0.1.0/26'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefixes: [
            '10.0.6.0/26'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'private-endpoints'
        properties: {
          addressPrefixes: [
            '10.0.2.0/24'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'foundry-agent-subnet'
        properties: {
          addressPrefixes: [
            '10.0.3.0/24'
          ]
          natGateway: {
            id: natGateways_foundry_nat_gateway_name_resource.id
          }
          delegations: [
            {
              name: 'Microsoft.App/environments'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'aca-infra-subnet'
        properties: {
          addressPrefixes: [
            '10.0.4.0/23'
          ]
          natGateway: {
            id: natGateways_foundry_nat_gateway_name_resource.id
          }
          delegations: [
            {
              name: 'Microsoft.App/environments'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
    ]
    virtualNetworkPeerings: []
    enableDdosProtection: false
  }
}

resource privateEndpointsSubnet 'Microsoft.Network/virtualNetworks/subnets@2025-07-01' existing = {
  parent: virtualNetworks_vnet_name_resource
  name: 'private-endpoints'
}

resource foundryAgentSubnet 'Microsoft.Network/virtualNetworks/subnets@2025-07-01' existing = {
  parent: virtualNetworks_vnet_name_resource
  name: 'foundry-agent-subnet'
}

resource acaInfraSubnet 'Microsoft.Network/virtualNetworks/subnets@2025-07-01' existing = {
  parent: virtualNetworks_vnet_name_resource
  name: 'aca-infra-subnet'
}

@description('Resource ID of the virtual network.')
output vnetId string = virtualNetworks_vnet_name_resource.id

@description('Name of the virtual network.')
output vnetName string = virtualNetworks_vnet_name_resource.name

@description('Resource ID of the private endpoints subnet.')
output privateEndpointsSubnetId string = privateEndpointsSubnet.id

@description('Resource ID of the Foundry agent subnet.')
output foundryAgentSubnetId string = foundryAgentSubnet.id

@description('Resource ID of the Container Apps infrastructure subnet.')
output acaInfraSubnetId string = acaInfraSubnet.id
