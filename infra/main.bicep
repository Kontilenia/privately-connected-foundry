targetScope = 'resourceGroup'

@description('Azure region for regional resources.')
param location string = 'swedencentral'

@description('Name of the virtual network.')
param virtualNetworks_vnet_name string = 'vnet'

@description('Name of the NAT gateway public IP (StandardV2).')
param publicIPAddresses_nat_pip_name string = 'nat-pip'

@description('Name of the standalone public IP.')
param publicIPAddresses_nat_public_ip_name string = 'nat-public-ip'

@description('Name of the NAT gateway.')
param natGateways_foundry_nat_gateway_name string = 'foundry-nat-gateway'

@description('Name of the private endpoint for the AI Foundry account.')
param privateEndpoints_pe_foundry_name string = 'pe-foundry'

@description('Name of the AI Foundry (Cognitive Services) account.')
param accounts_ais_costestimation_dev_name string = 'ais-costestimation-dev'

@description('Name of the privatelink.openai.azure.com private DNS zone.')
param privateDnsZones_privatelink_openai_azure_com_name string = 'privatelink.openai.azure.com'

@description('Name of the privatelink.services.ai.azure.com private DNS zone.')
param privateDnsZones_privatelink_services_ai_azure_com_name string = 'privatelink.services.ai.azure.com'

@description('Name of the privatelink.cognitiveservices.azure.com private DNS zone.')
param privateDnsZones_privatelink_cognitiveservices_azure_com_name string = 'privatelink.cognitiveservices.azure.com'

@description('Name of the Azure Container Registry (globally unique, alphanumeric).')
param containerRegistryName string = 'acr${uniqueString(resourceGroup().id)}'

@description('Name of the user-assigned managed identity used by the container app.')
param containerAppIdentityName string = 'id-costestimation-app'

@description('Name of the Log Analytics workspace for the Container Apps environment.')
param logAnalyticsWorkspaceName string = 'log-costestimation-dev'

@description('Name of the Container Apps managed environment.')
param managedEnvironmentName string = 'cae-costestimation-dev'

@description('Name of the container app.')
param containerAppName string = 'ca-costestimation-backend'

@description('Repository name of the backend image within the registry.')
param backendImageName string = 'costestimation-backend'

@description('Tag of the backend image.')
param backendImageTag string = 'latest'

@description('Name of the Bastion public IP address.')
param bastionPublicIpName string = 'bastion-pip'

@description('Name of the Azure Bastion host.')
param bastionHostName string = 'cost-estimation-bastion'

@description('Name of the management virtual machine.')
param managementVmName string = 'cost-estimation-mgnt-vm'

@description('Administrator username for the management virtual machine.')
param managementVmAdminUsername string = 'local-admin'

@description('Name of the management virtual machine network interface.')
param managementVmNicName string = 'cost-estimation-mgnt-vm475'

@description('Name of the management virtual machine network security group.')
param managementVmNsgName string = 'cost-estimation-mgnt-vm-nsg'

@description('Name of the Container Apps private DNS zone.')
param containerAppPrivateDnsZoneName string = 'thankfulbush-a35621e6.swedencentral.azurecontainerapps.io'

module networking 'modules/networking.bicep' = {
  name: 'networking'
  params: {
    location: location
    virtualNetworks_vnet_name: virtualNetworks_vnet_name
    publicIPAddresses_nat_pip_name: publicIPAddresses_nat_pip_name
    publicIPAddresses_nat_public_ip_name: publicIPAddresses_nat_public_ip_name
    natGateways_foundry_nat_gateway_name: natGateways_foundry_nat_gateway_name
  }
}

module managementVm 'modules/management-vm.bicep' = {
  params: {
    location: location
    managementVmName: managementVmName
    managementVmAdminUsername: managementVmAdminUsername
    managementVmNicName: managementVmNicName
    managementVmNsgName: managementVmNsgName
    virtualNetworkId: networking.outputs.vnetId
  }
}

module bastion 'modules/bastion.bicep' = {
  params: {
    location: location
    bastionPublicIpName: bastionPublicIpName
    bastionHostName: bastionHostName
    virtualNetworkId: networking.outputs.vnetId
  }
}

module containerAppPrivateDns 'modules/container-app-private-dns.bicep' = {
  params: {
    privateDnsZoneName: containerAppPrivateDnsZoneName
    virtualNetworkId: networking.outputs.vnetId
  }
}

module identity 'modules/identity.bicep' = {
  name: 'identity'
  params: {
    location: location
    identityName: containerAppIdentityName
  }
}

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  params: {
    location: location
    logAnalyticsWorkspaceName: logAnalyticsWorkspaceName
  }
}

module containerRegistry 'modules/containerRegistry.bicep' = {
  name: 'containerRegistry'
  params: {
    location: location
    containerRegistryName: containerRegistryName
  }
}

module privateDns 'modules/privateDns.bicep' = {
  name: 'privateDns'
  params: {
    privateDnsZones_privatelink_cognitiveservices_azure_com_name: privateDnsZones_privatelink_cognitiveservices_azure_com_name
    privateDnsZones_privatelink_openai_azure_com_name: privateDnsZones_privatelink_openai_azure_com_name
    privateDnsZones_privatelink_services_ai_azure_com_name: privateDnsZones_privatelink_services_ai_azure_com_name
    accounts_ais_costestimation_dev_name: accounts_ais_costestimation_dev_name
    vnetId: networking.outputs.vnetId
  }
}

module foundry 'modules/foundry.bicep' = {
  name: 'foundry'
  params: {
    location: location
    accounts_ais_costestimation_dev_name: accounts_ais_costestimation_dev_name
    foundryAgentSubnetId: networking.outputs.foundryAgentSubnetId
  }
}

module roleAssignments 'modules/roleAssignments.bicep' = {
  name: 'roleAssignments'
  params: {
    accountName: foundry.outputs.accountName
    containerRegistryName: containerRegistry.outputs.name
    principalId: identity.outputs.principalId
  }
}

module privateEndpoint 'modules/privateEndpoint.bicep' = {
  name: 'privateEndpoint'
  params: {
    location: location
    privateEndpoints_pe_foundry_name: privateEndpoints_pe_foundry_name
    accountId: foundry.outputs.accountId
    privateEndpointsSubnetId: networking.outputs.privateEndpointsSubnetId
    cognitiveServicesZoneId: privateDns.outputs.cognitiveServicesZoneId
    openaiZoneId: privateDns.outputs.openaiZoneId
    servicesAiZoneId: privateDns.outputs.servicesAiZoneId
  }
}

module containerApp 'modules/containerApp.bicep' = {
  name: 'containerApp'
  dependsOn: [
    roleAssignments
  ]
  params: {
    location: location
    managedEnvironmentName: managedEnvironmentName
    containerAppName: containerAppName
    infrastructureSubnetId: networking.outputs.acaInfraSubnetId
    logAnalyticsCustomerId: monitoring.outputs.customerId
    logAnalyticsSharedKey: monitoring.outputs.primarySharedKey
    identityResourceId: identity.outputs.resourceId
    identityClientId: identity.outputs.clientId
    containerRegistryLoginServer: containerRegistry.outputs.loginServer
    containerImage: '${containerRegistry.outputs.loginServer}/${backendImageName}:${backendImageTag}'
    foundryProjectEndpoint: foundry.outputs.projectEndpoint
    foundryModel: foundry.outputs.modelDeploymentName
  }
}

@description('Resource ID of the virtual network.')
output vnetId string = networking.outputs.vnetId

@description('Resource ID of the Container Apps infrastructure subnet (reserved for the Container App Environment and container app).')
output acaInfraSubnetId string = networking.outputs.acaInfraSubnetId

@description('Resource ID of the AI Foundry account.')
output accountId string = foundry.outputs.accountId

@description('Login server of the Azure Container Registry.')
output containerRegistryLoginServer string = containerRegistry.outputs.loginServer

@description('Full backend image reference the container app pulls.')
output backendImage string = '${containerRegistry.outputs.loginServer}/${backendImageName}:${backendImageTag}'

@description('Fully qualified domain name of the container app (resolvable inside the VNet).')
output containerAppFqdn string = containerApp.outputs.containerAppFqdn
