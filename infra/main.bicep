targetScope = 'resourceGroup'

// Deploys into an existing resource group (rg-snake-game-<environmentName>).
// The resource group itself is created once, out-of-band, because the
// deployment identity is intentionally scoped to Contributor on just the
// uat/prod resource groups rather than Contributor on the whole subscription.

@description('Deployment environment. Controls resource naming and keeps uat/prod fully isolated.')
@allowed([
  'uat'
  'prod'
])
param environmentName string

@description('Azure region for all resources')
param location string = 'eastasia'

@description('Base name used to build the Static Web App name')
param appBaseName string = 'tidusong-snake-game'

@description('SKU tier for the Static Web App')
@allowed([
  'Free'
  'Standard'
])
param skuName string = 'Free'

var staticWebAppName = '${appBaseName}-${environmentName}'

module staticWebApp 'modules/static-web-app.bicep' = {
  name: 'staticWebApp-${environmentName}'
  params: {
    name: staticWebAppName
    location: location
    skuName: skuName
  }
}

output staticWebAppName string = staticWebApp.outputs.name
output defaultHostname string = staticWebApp.outputs.defaultHostname
