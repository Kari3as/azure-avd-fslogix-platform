param location string = resourceGroup().location
param vnetName string = 'vnet-avd-lab'

resource vnet 'Microsoft.Network/virtualNetworks@2026-03-01'= {
  name:vnetName
  location: location
  properties:{
    addressSpace:{
        addressPrefixes:[
          '10.10.0.0/16'
          ]

      }
      subnets:[
        {
          name: 'snet-avd'
          properties:{
            addressPrefix: '10.10.1.0/24'
          }
        }
      ]
  }
}
