// ──────────────────────────────────────────────────────────────────────────────
// Azure AI Foundry Landing Zone MVP — Main Orchestrator
// Subscription-scoped deployment that creates the RG and all child resources.
// ──────────────────────────────────────────────────────────────────────────────

targetScope = 'subscription'

metadata name = 'ai-foundry-mvp'
metadata description = 'Azure AI Foundry landing zone MVP with private-by-design networking, governance, and observability.'

// ─── Parameters ──────────────────────────────────────────────────────────────

// General
@description('Required. Azure region for all resources.')
param location string

@description('Required. Environment name (e.g., dev, staging, prod).')
@allowed([
  'dev'
  'staging'
  'prod'
])
param environment string

@description('Required. Base name used for resource naming (3-12 chars).')
@minLength(3)
@maxLength(12)
param baseName string

@description('Optional. Tags applied to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

// Resource Group
@description('Optional. Name of the resource group. Defaults to rg-ai-foundry-{environment}.')
param resourceGroupName string = 'rg-ai-foundry-${environment}'

// Networking
@description('Required. Address prefixes for the spoke VNet (e.g., ["10.100.0.0/16"]).')
param vnetAddressPrefixes array

@description('Required. CIDR for the private endpoints subnet (e.g., "10.100.1.0/24").')
param snetPrivateEndpointsCidr string

@description('Required. CIDR for the platform services subnet (e.g., "10.100.2.0/24").')
param snetServicesCidr string

@description('Required. CIDR for the AI agent services subnet (e.g., "10.100.3.0/24").')
param snetAgentsCidr string

// Monitoring
@description('Optional. Log Analytics data retention in days.')
@minValue(30)
@maxValue(730)
param logRetentionInDays int = 90

// AI Foundry
@description('Optional. AI model deployments to create.')
param aiModelDeployments array = []

@description('Optional. Enable resource lock on AI Foundry resources.')
param enableAiFoundryLock bool = false

@description('Optional. Custom AI Foundry project name.')
param aiProjectName string = ''

@description('Optional. Custom AI Foundry project display name.')
param aiProjectDisplayName string = ''

@description('Optional. Custom AI Foundry project description.')
param aiProjectDescription string = ''

// Policy
@description('Optional. Allowed Azure regions for policy enforcement.')
param allowedLocations array = [
  'eastus'
]

@description('Optional. Required tag names for policy enforcement.')
param requiredTagNames array = [
  'Environment'
  'CostCenter'
  'Owner'
]

// ─── Computed Values ─────────────────────────────────────────────────────────

var deploymentTags = union(tags, {
  Environment: environment
  ManagedBy: 'Bicep'
  Project: 'AI-Foundry-MVP'
})

var vnetName = 'vnet-ai-foundry-${environment}'
var workspaceName = 'law-ai-foundry-${environment}'
var identityName = 'id-ai-foundry-${environment}'

// ─── Resource Group ──────────────────────────────────────────────────────────

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: deploymentTags
}

// ─── 1. Networking ───────────────────────────────────────────────────────────

module networking 'modules/networking/main.bicep' = {
  name: 'deploy-networking'
  scope: rg
  params: {
    location: location
    vnetName: vnetName
    vnetAddressPrefixes: vnetAddressPrefixes
    snetPrivateEndpointsCidr: snetPrivateEndpointsCidr
    snetServicesCidr: snetServicesCidr
    snetAgentsCidr: snetAgentsCidr
    tags: deploymentTags
    enableTelemetry: enableTelemetry
  }
}

// ─── 2. Private DNS ──────────────────────────────────────────────────────────

module dns 'modules/dns/main.bicep' = {
  name: 'deploy-dns'
  scope: rg
  params: {
    vnetResourceId: networking.outputs.vnetResourceId
    tags: deploymentTags
    enableTelemetry: enableTelemetry
  }
}

// ─── 3. Monitoring ───────────────────────────────────────────────────────────

module monitoring 'modules/monitoring/main.bicep' = {
  name: 'deploy-monitoring'
  scope: rg
  params: {
    location: location
    workspaceName: workspaceName
    retentionInDays: logRetentionInDays
    tags: deploymentTags
    enableTelemetry: enableTelemetry
  }
}

// ─── 4. Identity ─────────────────────────────────────────────────────────────

module identity 'modules/identity/main.bicep' = {
  name: 'deploy-identity'
  scope: rg
  params: {
    location: location
    identityName: identityName
    tags: deploymentTags
    enableTelemetry: enableTelemetry
  }
}

// ─── 5. AI Foundry ───────────────────────────────────────────────────────────

module aiFoundry 'modules/ai-foundry/main.bicep' = {
  name: 'deploy-ai-foundry'
  scope: rg
  params:{
    baseName: baseName
    location: location
    privateEndpointSubnetResourceId: networking.outputs.snetPrivateEndpointsResourceId
    cognitiveServicesDnsZoneId: dns.outputs.cognitiveServicesDnsZoneId
    openAiDnsZoneId: dns.outputs.openAiDnsZoneId
    aiServicesDnsZoneId: dns.outputs.aiServicesDnsZoneId
    keyVaultDnsZoneId: dns.outputs.keyVaultDnsZoneId
    blobStorageDnsZoneId: dns.outputs.blobStorageDnsZoneId
    searchDnsZoneId: dns.outputs.searchDnsZoneId
    cosmosDbDnsZoneId: dns.outputs.cosmosDbDnsZoneId
    managedIdentityPrincipalId: identity.outputs.identityPrincipalId
    aiModelDeployments: aiModelDeployments
    enableLock: enableAiFoundryLock
    projectName: aiProjectName
    projectDisplayName: aiProjectDisplayName
    projectDescription: aiProjectDescription
    tags: deploymentTags
    enableTelemetry: enableTelemetry
  }
}

// ─── 6. Policy ───────────────────────────────────────────────────────────────

module policy 'modules/policy/main.bicep' = {
  name: 'deploy-policy'
  scope: rg
  params: {
    location: location
    allowedLocations: allowedLocations
    requiredTagNames: requiredTagNames
    tags: deploymentTags
  }
}

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Name of the deployed resource group.')
output resourceGroupName string = rg.name

@description('Resource ID of the spoke VNet.')
output vnetResourceId string = networking.outputs.vnetResourceId

@description('Resource ID of the Log Analytics workspace.')
output logAnalyticsWorkspaceId string = monitoring.outputs.workspaceResourceId

@description('Name of the managed identity.')
output managedIdentityName string = identity.outputs.identityName

@description('Client ID of the managed identity.')
output managedIdentityClientId string = identity.outputs.identityClientId

@description('Name of the AI Foundry (AI Services) account.')
output aiServicesName string = aiFoundry.outputs.aiServicesName

@description('Name of the AI Foundry project.')
output aiProjectOutputName string = aiFoundry.outputs.aiProjectName

@description('Name of the Key Vault.')
output keyVaultName string = aiFoundry.outputs.keyVaultName

@description('Name of the Storage Account.')
output storageAccountName string = aiFoundry.outputs.storageAccountName

@description('Name of the AI Search service.')
output aiSearchName string = aiFoundry.outputs.aiSearchName
