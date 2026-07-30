@description('Azure region for the private endpoint.')
param location string = 'swedencentral'

@description('Name of the private endpoint for the AI Foundry account.')
param privateEndpoints_pe_foundry_name string

@description('Resource ID of the AI Foundry account to connect to.')
param accountId string

@description('Resource ID of the subnet that hosts the private endpoint.')
param privateEndpointsSubnetId string

@description('Resource ID of the privatelink.cognitiveservices.azure.com zone.')
param cognitiveServicesZoneId string

@description('Resource ID of the privatelink.openai.azure.com zone.')
param openaiZoneId string

@description('Resource ID of the privatelink.services.ai.azure.com zone.')
param servicesAiZoneId string

resource privateEndpoints_pe_foundry_name_resource 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  name: privateEndpoints_pe_foundry_name
  location: location
  properties: {
    privateLinkServiceConnections: [
      {
        name: privateEndpoints_pe_foundry_name
        properties: {
          privateLinkServiceId: accountId
          groupIds: [
            'account'
          ]
          privateLinkServiceConnectionState: {
            status: 'Approved'
            description: 'Approved'
            actionsRequired: 'None'
          }
        }
      }
    ]
    manualPrivateLinkServiceConnections: []
    customNetworkInterfaceName: '${privateEndpoints_pe_foundry_name}-nic'
    subnet: {
      id: privateEndpointsSubnetId
    }
    ipConfigurations: []
    customDnsConfigs: []
    ipVersionType: 'IPv4'
  }
}

resource privateEndpoints_pe_foundry_name_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: privateEndpoints_pe_foundry_name_resource
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-cognitiveservices'
        properties: {
          privateDnsZoneId: cognitiveServicesZoneId
        }
      }
      {
        name: 'privatelink-openai'
        properties: {
          privateDnsZoneId: openaiZoneId
        }
      }
      {
        name: 'privatelink-services-ai'
        properties: {
          privateDnsZoneId: servicesAiZoneId
        }
      }
    ]
  }
}
