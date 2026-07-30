@description('Azure region for the Container Apps resources.')
param location string = 'swedencentral'

@description('Name of the Container Apps managed environment.')
param managedEnvironmentName string

@description('Name of the container app.')
param containerAppName string

@description('Resource ID of the infrastructure subnet used by the managed environment.')
param infrastructureSubnetId string

@description('Customer (workspace) ID of the Log Analytics workspace.')
param logAnalyticsCustomerId string

@description('Primary shared key of the Log Analytics workspace.')
@secure()
param logAnalyticsSharedKey string

@description('Resource ID of the user-assigned managed identity.')
param identityResourceId string

@description('Client ID of the user-assigned managed identity (consumed by DefaultAzureCredential).')
param identityClientId string

@description('Login server of the Azure Container Registry.')
param containerRegistryLoginServer string

@description('Container image to deploy (e.g. myregistry.azurecr.io/costestimation-backend:latest).')
param containerImage string

@description('AI Foundry project endpoint the backend connects to.')
param foundryProjectEndpoint string

@description('Foundry model deployment name.')
param foundryModel string

@description('Port the container listens on.')
param targetPort int = 7860

resource managedEnvironment 'Microsoft.App/managedEnvironments@2025-01-01' = {
  name: managedEnvironmentName
  location: location
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logAnalyticsCustomerId
        sharedKey: logAnalyticsSharedKey
      }
    }
    vnetConfiguration: {
      infrastructureSubnetId: infrastructureSubnetId
      internal: true
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    zoneRedundant: false
  }
}

resource containerApp 'Microsoft.App/containerApps@2025-01-01' = {
  name: containerAppName
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identityResourceId}': {}
    }
  }
  properties: {
    environmentId: managedEnvironment.id
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: targetPort
        transport: 'auto'
        allowInsecure: false
        traffic: [
          {
            weight: 100
            latestRevision: true
          }
        ]
      }
      registries: [
        {
          server: containerRegistryLoginServer
          identity: identityResourceId
        }
      ]
    }
    template: {
      containers: [
        {
          name: 'backend'
          image: containerImage
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          env: [
            {
              name: 'FOUNDRY_PROJECT_ENDPOINT'
              value: foundryProjectEndpoint
            }
            {
              name: 'FOUNDRY_MODEL'
              value: foundryModel
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: identityClientId
            }
            {
              name: 'GRADIO_SERVER_NAME'
              value: '0.0.0.0'
            }
            {
              name: 'GRADIO_SERVER_PORT'
              value: string(targetPort)
            }
          ]
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
      }
    }
  }
}

@description('Fully qualified domain name of the container app (resolvable inside the VNet).')
output containerAppFqdn string = containerApp.properties.configuration.ingress.fqdn

@description('Resource ID of the Container Apps managed environment.')
output managedEnvironmentId string = managedEnvironment.id
