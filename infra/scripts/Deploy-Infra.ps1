<#
.SYNOPSIS
    Provisions the Azure infrastructure (resource group + Static Web App) for one
    environment of the Snake Game project.

.DESCRIPTION
    This script is meant to be run manually by a developer who is already logged
    in with their own Azure identity (az login). It does NOT use a service
    principal / app registration — infrastructure changes are deliberately kept
    out of CI/CD so that no standing Azure AD identity needs to exist in the
    Azure AD tenant. GitHub Actions only uploads already-built app content using
    a per-environment Static Web App deployment token (see
    .github/workflows/azure-static-web-apps.yml).

.PARAMETER EnvironmentName
    Which environment to provision: 'uat' or 'prod'.

.PARAMETER SubscriptionId
    Azure subscription to deploy into. Defaults to the Visual Studio
    Professional Subscription used for this personal project.

.PARAMETER Location
    Azure region for the resource group and Static Web App.

.EXAMPLE
    az login
    ./infra/scripts/Deploy-Infra.ps1 -EnvironmentName uat
    ./infra/scripts/Deploy-Infra.ps1 -EnvironmentName prod
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('uat', 'prod')]
    [string]$EnvironmentName,

    [string]$SubscriptionId = '4081a274-6582-4c32-8ca1-ded6893e032d',

    [string]$Location = 'eastasia'
)

$ErrorActionPreference = 'Stop'

$resourceGroupName = "rg-snake-game-$EnvironmentName"
$staticWebAppName = "tidusong-snake-game-$EnvironmentName"
$bicepTemplate = Join-Path $PSScriptRoot '..\main.bicep'

Write-Host "Setting active subscription to $SubscriptionId ..." -ForegroundColor Cyan
az account set --subscription $SubscriptionId

Write-Host "Ensuring resource group '$resourceGroupName' exists in $Location ..." -ForegroundColor Cyan
az group create --name $resourceGroupName --location $Location --output none

Write-Host "Deploying infrastructure (Bicep) for environment '$EnvironmentName' ..." -ForegroundColor Cyan
az deployment group create `
    --resource-group $resourceGroupName `
    --template-file $bicepTemplate `
    --parameters environmentName=$EnvironmentName `
    --output none

Write-Host "Fetching Static Web App deployment token ..." -ForegroundColor Cyan
$token = az staticwebapp secrets list `
    --name $staticWebAppName `
    --resource-group $resourceGroupName `
    --query 'properties.apiKey' `
    --output tsv

Write-Host ""
Write-Host "Done. Resource group '$resourceGroupName' and Static Web App '$staticWebAppName' are ready." -ForegroundColor Green
Write-Host ""
Write-Host "Next step: add this value as the 'AZURE_STATIC_WEB_APPS_API_TOKEN' secret" -ForegroundColor Yellow
Write-Host "on the '$EnvironmentName' GitHub Environment (Settings > Environments > $EnvironmentName > Secrets):" -ForegroundColor Yellow
Write-Host $token
