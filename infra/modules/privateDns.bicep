@description('Name of the privatelink.cognitiveservices.azure.com private DNS zone.')
param privateDnsZones_privatelink_cognitiveservices_azure_com_name string

@description('Name of the privatelink.openai.azure.com private DNS zone.')
param privateDnsZones_privatelink_openai_azure_com_name string

@description('Name of the privatelink.services.ai.azure.com private DNS zone.')
param privateDnsZones_privatelink_services_ai_azure_com_name string

@description('Name of the Cognitive Services account (used for the A records).')
param accounts_ais_costestimation_dev_name string

@description('Resource ID of the virtual network to link the DNS zones to.')
param vnetId string

@description('Name of the virtual network link on each private DNS zone.')
param virtualNetworkLinkName string = 'hhvowztkdokam'

resource privateDnsZones_privatelink_cognitiveservices_azure_com_name_resource 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: privateDnsZones_privatelink_cognitiveservices_azure_com_name
  location: 'global'
  properties: {}
}

resource privateDnsZones_privatelink_openai_azure_com_name_resource 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: privateDnsZones_privatelink_openai_azure_com_name
  location: 'global'
  properties: {}
}

resource privateDnsZones_privatelink_services_ai_azure_com_name_resource 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: privateDnsZones_privatelink_services_ai_azure_com_name
  location: 'global'
  properties: {}
}

resource privateDnsZones_privatelink_cognitiveservices_azure_com_name_ais_costestimation_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privateDnsZones_privatelink_cognitiveservices_azure_com_name_resource
  name: accounts_ais_costestimation_dev_name
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.0.2.4'
      }
    ]
  }
}

resource privateDnsZones_privatelink_openai_azure_com_name_ais_costestimation_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privateDnsZones_privatelink_openai_azure_com_name_resource
  name: accounts_ais_costestimation_dev_name
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.0.2.4'
      }
    ]
  }
}

resource privateDnsZones_privatelink_services_ai_azure_com_name_ais_costestimation_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privateDnsZones_privatelink_services_ai_azure_com_name_resource
  name: accounts_ais_costestimation_dev_name
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.0.2.6'
      }
    ]
  }
}

resource Microsoft_Network_privateDnsZones_SOA_privateDnsZones_privatelink_cognitiveservices_azure_com_name 'Microsoft.Network/privateDnsZones/SOA@2024-06-01' = {
  parent: privateDnsZones_privatelink_cognitiveservices_azure_com_name_resource
  name: '@'
  properties: {
    ttl: 3600
    soaRecord: {
      email: 'azureprivatedns-host.microsoft.com'
      expireTime: 2419200
      host: 'azureprivatedns.net'
      minimumTtl: 10
      refreshTime: 3600
      retryTime: 300
      serialNumber: 1
    }
  }
}

resource Microsoft_Network_privateDnsZones_SOA_privateDnsZones_privatelink_openai_azure_com_name 'Microsoft.Network/privateDnsZones/SOA@2024-06-01' = {
  parent: privateDnsZones_privatelink_openai_azure_com_name_resource
  name: '@'
  properties: {
    ttl: 3600
    soaRecord: {
      email: 'azureprivatedns-host.microsoft.com'
      expireTime: 2419200
      host: 'azureprivatedns.net'
      minimumTtl: 10
      refreshTime: 3600
      retryTime: 300
      serialNumber: 1
    }
  }
}

resource Microsoft_Network_privateDnsZones_SOA_privateDnsZones_privatelink_services_ai_azure_com_name 'Microsoft.Network/privateDnsZones/SOA@2024-06-01' = {
  parent: privateDnsZones_privatelink_services_ai_azure_com_name_resource
  name: '@'
  properties: {
    ttl: 3600
    soaRecord: {
      email: 'azureprivatedns-host.microsoft.com'
      expireTime: 2419200
      host: 'azureprivatedns.net'
      minimumTtl: 10
      refreshTime: 3600
      retryTime: 300
      serialNumber: 1
    }
  }
}

resource privateDnsZones_privatelink_cognitiveservices_azure_com_name_hhvowztkdokam 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privateDnsZones_privatelink_cognitiveservices_azure_com_name_resource
  name: virtualNetworkLinkName
  location: 'global'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnetId
    }
  }
}

resource privateDnsZones_privatelink_openai_azure_com_name_hhvowztkdokam 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privateDnsZones_privatelink_openai_azure_com_name_resource
  name: virtualNetworkLinkName
  location: 'global'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnetId
    }
  }
}

resource privateDnsZones_privatelink_services_ai_azure_com_name_hhvowztkdokam 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privateDnsZones_privatelink_services_ai_azure_com_name_resource
  name: virtualNetworkLinkName
  location: 'global'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnetId
    }
  }
}

@description('Resource ID of the privatelink.cognitiveservices.azure.com zone.')
output cognitiveServicesZoneId string = privateDnsZones_privatelink_cognitiveservices_azure_com_name_resource.id

@description('Resource ID of the privatelink.openai.azure.com zone.')
output openaiZoneId string = privateDnsZones_privatelink_openai_azure_com_name_resource.id

@description('Resource ID of the privatelink.services.ai.azure.com zone.')
output servicesAiZoneId string = privateDnsZones_privatelink_services_ai_azure_com_name_resource.id
