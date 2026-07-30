@description('Azure region for the Log Analytics workspace.')
param location string = 'swedencentral'

@description('Name of the Log Analytics workspace used by the Container Apps environment.')
param logAnalyticsWorkspaceName string

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: logAnalyticsWorkspaceName
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

@description('Customer (workspace) ID of the Log Analytics workspace.')
output customerId string = workspace.properties.customerId

@description('Primary shared key of the Log Analytics workspace.')
@secure()
output primarySharedKey string = workspace.listKeys().primarySharedKey
