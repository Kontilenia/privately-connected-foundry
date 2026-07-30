@description('Azure region for the container registry.')
param location string = 'swedencentral'

@description('Name of the Azure Container Registry (globally unique, alphanumeric).')
param containerRegistryName string

resource registry 'Microsoft.ContainerRegistry/registries@2025-04-01' = {
  name: containerRegistryName
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    adminUserEnabled: false
  }
}

@description('Login server of the container registry.')
output loginServer string = registry.properties.loginServer

@description('Name of the container registry.')
output name string = registry.name

@description('Resource ID of the container registry.')
output id string = registry.id
