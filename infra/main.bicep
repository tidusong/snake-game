targetScope = 'subscription'

@description('Deployment environment. Controls resource naming and keeps uat/prod fully isolated.')
@allowed([
  'uat'
  'prod'
])
param environmentName string

@description('Azure region for all resources')
param location string = 'eastasia'

@description('Base name used to build resource group and Static Web App names')
param appBaseName string = 'tidusong-snake-game'

@description('SKU tier for the Static Web App')
@allowed([
  'Free'
  'Standard'
])
param skuName string = 'Free'

var resourceGroupName = 'rg-snake-game-${environmentName}'
var staticWebAppName = '${appBaseName}-${environmentName}'

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
}

module staticWebApp 'modules/static-web-app.bicep' = {
  name: 'staticWebApp-${environmentName}'
  scope: rg
  params: {
    name: staticWebAppName
    location: location
    skuName: skuName
  }
}

output resourceGroupName string = resourceGroupName
output staticWebAppName string = staticWebApp.outputs.name
output defaultHostname string = staticWebApp.outputs.defaultHostname
