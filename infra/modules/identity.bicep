@description('Azure region for the managed identity.')
param location string = 'swedencentral'

@description('Name of the user-assigned managed identity used by the container app.')
param identityName string

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30' = {
  name: identityName
  location: location
}

@description('Resource ID of the user-assigned managed identity.')
output resourceId string = identity.id

@description('Principal (object) ID of the user-assigned managed identity.')
output principalId string = identity.properties.principalId

@description('Client ID of the user-assigned managed identity.')
output clientId string = identity.properties.clientId

@description('Name of the user-assigned managed identity.')
output name string = identity.name
