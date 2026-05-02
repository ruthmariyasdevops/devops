@description('Application name (used as base for all resource names)')
param appName string

@description('Environment name')
@allowed(['dev', 'staging', 'prod'])
param environment string

@description('Azure region for all resources')
param location string = resourceGroup().location

@description('App Service SKU')
param appServiceSku string = 'P1v3'

@description('Tags applied to all resources')
param tags object = {
  application: appName
  environment: environment
  managedBy: 'bicep'
}

// ── Networking ───────────────────────────────────────────────────────────────
module networking 'modules/networking/vnet.bicep' = {
  name: 'deploy-networking'
  params: {
    appName: appName
    environment: environment
    location: location
    tags: tags
  }
}

// ── Key Vault ────────────────────────────────────────────────────────────────
module keyVault 'modules/keyvault/keyvault.bicep' = {
  name: 'deploy-keyvault'
  params: {
    appName: appName
    environment: environment
    location: location
    tags: tags
  }
}

// ── App Service ──────────────────────────────────────────────────────────────
module appService 'modules/appservice/appservice.bicep' = {
  name: 'deploy-appservice'
  params: {
    appName: appName
    environment: environment
    location: location
    sku: appServiceSku
    keyVaultName: keyVault.outputs.keyVaultName
    subnetId: networking.outputs.appServiceSubnetId
    tags: tags
  }
}

// ── API Management ───────────────────────────────────────────────────────────
module apim 'modules/apim/apim.bicep' = if (environment != 'dev') {
  name: 'deploy-apim'
  params: {
    appName: appName
    environment: environment
    location: location
    backendUrl: appService.outputs.appServiceUrl
    tags: tags
  }
}

// ── Outputs ──────────────────────────────────────────────────────────────────
output appServiceUrl string = appService.outputs.appServiceUrl
output keyVaultName string = keyVault.outputs.keyVaultName
output appServicePrincipalId string = appService.outputs.principalId
