@description('Azure region for the AI Foundry account.')
param location string = 'swedencentral'

@description('Name of the AI Foundry (Cognitive Services) account.')
param accounts_ais_costestimation_dev_name string

@description('Resource ID of the Foundry agent subnet used for network injection and the capability host.')
param foundryAgentSubnetId string

resource accounts_ais_costestimation_dev_name_resource 'Microsoft.CognitiveServices/accounts@2026-05-01' = {
  name: accounts_ais_costestimation_dev_name
  location: location
  sku: {
    name: 'S0'
  }
  kind: 'AIServices'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    apiProperties: {}
    customSubDomainName: accounts_ais_costestimation_dev_name
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      virtualNetworkRules: []
      ipRules: [
        {
          value: '109.178.136.134'
        }
        {
          value: '79.131.15.198'
        }
      ]
    }
    networkInjections: [
      {
        scenario: 'agent'
        subnetArmId: foundryAgentSubnetId
        useMicrosoftManagedNetwork: false
      }
    ]
    allowProjectManagement: true
    defaultProject: 'proj-costestimation-dev'
    associatedProjects: [
      'proj-costestimation-dev'
    ]
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: false
    storedCompletionsDisabled: false
  }
}


resource accounts_ais_costestimation_dev_name_gpt_5_1 'Microsoft.CognitiveServices/accounts/deployments@2026-05-01' = {
  parent: accounts_ais_costestimation_dev_name_resource
  name: 'gpt-5.1'
  sku: {
    name: 'GlobalStandard'
    capacity: 1375
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: 'gpt-5.1'
      version: '2025-11-13'
    }
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
    currentCapacity: 1375
    raiPolicyName: 'Microsoft.DefaultV2'
    deploymentState: 'Running'
  }
}

resource accounts_ais_costestimation_dev_name_proj_costestimation_dev 'Microsoft.CognitiveServices/accounts/projects@2026-05-01' = {
  parent: accounts_ais_costestimation_dev_name_resource
  name: 'proj-costestimation-dev'
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    description: 'Default project created with the resource'
    displayName: 'proj-costestimation-dev'
  }
}


@description('Resource ID of the AI Foundry account.')
output accountId string = accounts_ais_costestimation_dev_name_resource.id

@description('Name of the AI Foundry account.')
output accountName string = accounts_ais_costestimation_dev_name_resource.name

@description('AI Foundry project endpoint for the default project.')
output projectEndpoint string = 'https://${accounts_ais_costestimation_dev_name}.services.ai.azure.com/api/projects/proj-costestimation-dev'

@description('Name of the model deployment.')
output modelDeploymentName string = accounts_ais_costestimation_dev_name_gpt_5_1.name
