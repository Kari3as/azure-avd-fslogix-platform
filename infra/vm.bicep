param location string = resourceGroup().location

@description('VMname. Also the OS computer name, so the max 15 characters on Windows.')
@minLength(3)
@maxLength(15)
param vmName string

@description('VM size. Limited to cheap sizes for this lab.')
@allowed([
  'Standard_D2s_v4'
])
param vmSize string ='Standard_D2s_v4'

param vnetName string = 'vnet-avd-lab'
param subnetName string = 'snet-avd'

param adminUsername string

@secure()
param adminPassword string

resource vnet 'Microsoft.Network/virtualNetworks@2026-03-01' existing = {
  name: vnetName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2026-03-01' existing = {
  parent: vnet
  name: subnetName
}

resource nic 'Microsoft.Network/networkInterfaces@2026-03-01' = {
  name:'${vmName}-nic'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: subnet.id
          }
          privateIPAllocationMethod: 'Dynamic'
        }
      }
    ]
  }
}

resource vm'Microsoft.Compute/virtualMachines@2026-04-01'={
  name : vmName
  location: location
  properties: {
    hardwareProfile:{
      vmSize: vmSize
    }
    osProfile:{
    computerName: vmName
    adminUsername: adminUsername
    adminPassword: adminPassword
    }
    storageProfile:{
      imageReference:{
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: '2022-datacenter-azure-edition'
        version: 'latest'
      }
      osDisk:{
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk:{
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    networkProfile:{
      networkInterfaces:[
        {
          id: nic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
  }
}
