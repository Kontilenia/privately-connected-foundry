@description('Name of the AI Foundry account to grant data-plane access on.')
param accountName string

@description('Name of the container registry to grant pull access on.')
param containerRegistryName string

@description('Principal (object) ID of the container app managed identity.')
param principalId string

@description('Role definition ID for pulling images from the registry (AcrPull).')
param acrPullRoleDefinitionId string = '7f951dda-4ed3-4680-a7ca-43fe172d538d'

@description('Role definition ID for using the AI Foundry account data plane (Azure AI User).')
param aiUserRoleDefinitionId string = '53ca6127-db72-4b80-b1b0-d745d6d5456d'

resource account 'Microsoft.CognitiveServices/accounts@2026-05-01' existing = {
  name: accountName
}

resource registry 'Microsoft.ContainerRegistry/registries@2025-04-01' existing = {
  name: containerRegistryName
}

resource acrPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: registry
  name: guid(registry.id, principalId, acrPullRoleDefinitionId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', acrPullRoleDefinitionId)
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

resource aiUser 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: account
  name: guid(account.id, principalId, aiUserRoleDefinitionId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', aiUserRoleDefinitionId)
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}
