@description('Azure region for Azure Bastion resources.')
param location string

@description('Name of the Bastion public IP address.')
param bastionPublicIpName string

@description('Name of the Azure Bastion host.')
param bastionHostName string

@description('Resource ID of the virtual network.')
param virtualNetworkId string

resource bastionPublicIp 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  name: bastionPublicIpName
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
    ipAddress: '4.166.105.94'
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
    idleTimeoutInMinutes: 4
    ipTags: []
  }
}

resource bastionHost 'Microsoft.Network/bastionHosts@2025-07-01' = {
  name: bastionHostName
  location: location
  sku: {
    name: 'Standard'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
  properties: {
    dnsName: 'bst-d044a71d-2f9b-4c0b-b665-f3810cf83ad1.bastion.azure.com'
    scaleUnits: 2
    enableTunneling: true
    enableIpConnect: true
    disableCopyPaste: false
    enableShareableLink: true
    enableKerberos: false
    enableSessionRecording: false
    enablePrivateOnlyBastion: false
    ipConfigurations: [
      {
        name: 'IpConf'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: bastionPublicIp.id
          }
          subnet: {
            id: '${virtualNetworkId}/subnets/AzureBastionSubnet'
          }
        }
      }
    ]
  }
}
