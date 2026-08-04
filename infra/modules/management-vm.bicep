@description('Azure region for the management virtual machine resources.')
param location string

@description('Name of the management virtual machine.')
param managementVmName string

@description('Administrator username for the management virtual machine.')
param managementVmAdminUsername string

@description('Name of the management virtual machine network interface.')
param managementVmNicName string

@description('Name of the management virtual machine network security group.')
param managementVmNsgName string

@description('Resource ID of the virtual network.')
param virtualNetworkId string

resource managementVmNsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  name: managementVmNsgName
  location: location
  properties: {
    securityRules: []
  }
}

resource managementVmNic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  name: managementVmNicName
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAddress: '10.0.0.4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '${virtualNetworkId}/subnets/default'
          }
          primary: true
          privateIPAddressVersion: 'IPv4'
        }
      }
    ]
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    disableTcpStateTracking: false
    networkSecurityGroup: {
      id: managementVmNsg.id
    }
    nicType: 'Standard'
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
  }
}

resource managementVm 'Microsoft.Compute/virtualMachines@2025-11-01' = {
  name: managementVmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_D4s_v7'
    }
    additionalCapabilities: {
      hibernationEnabled: false
    }
    storageProfile: {
      imageReference: {
        publisher: 'microsoftwindowsdesktop'
        offer: 'windows-11'
        sku: 'win11-25h2-ent'
        version: 'latest'
      }
      osDisk: {
        osType: 'Windows'
        name: '${managementVmName}_OsDisk_1_aec4f56d561b423c8fd58f3b6f3175a2'
        createOption: 'FromImage'
        caching: 'ReadWrite'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
          id: resourceId('Microsoft.Compute/disks', '${managementVmName}_OsDisk_1_aec4f56d561b423c8fd58f3b6f3175a2')
        }
        deleteOption: 'Delete'
        diskSizeGB: 127
      }
      dataDisks: [
        {
          lun: 0
          name: '${managementVmName}_DataDisk_0'
          createOption: 'Attach'
          caching: 'ReadOnly'
          writeAcceleratorEnabled: false
          managedDisk: {
            storageAccountType: 'Premium_LRS'
            id: resourceId('Microsoft.Compute/disks', '${managementVmName}_DataDisk_0')
          }
          deleteOption: 'Detach'
          diskSizeGB: 256
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
    }
    osProfile: {
      computerName: 'cost-estimation'
      windowsConfiguration: {
        provisionVMAgent: true
        enableAutomaticUpdates: true
        patchSettings: {
          patchMode: 'AutomaticByOS'
          assessmentMode: 'ImageDefault'
          enableHotpatching: false
        }
      }
      secrets: []
      allowExtensionOperations: true
      requireGuestProvisionSignal: true
      adminUsername: managementVmAdminUsername
    }
    securityProfile: {
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
      securityType: 'TrustedLaunch'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: managementVmNic.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    licenseType: 'Windows_Client'
  }
}
