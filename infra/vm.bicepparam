using 'vm.bicep'

param vmName = 'vm-avd-01'
param adminUsername  = 'avdadmin'
param adminPassword = readEnvironmentVariable('ADMIN_PASSWORD')
