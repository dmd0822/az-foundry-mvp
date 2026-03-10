// ──────────────────────────────────────────────────────────────────────────────
// Module: AI Foundry
// Deploys AI Foundry Hub + Project with associated resources using AVM pattern.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'ai-foundry'
metadata description = 'AI Foundry Hub, Project, Key Vault, Storage, AI Search, and Cosmos DB with private endpoints.'

import { deploymentType } from 'br/public:avm/res/cognitive-services/account:0.13.2'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Base name for AI Foundry resources (3-12 chars).')
@minLength(3)
@maxLength(12)
param baseName string

@description('Required. Azure region for AI Foundry resources.')
param location string

@description('Required. Resource ID of the private endpoints subnet.')
param privateEndpointSubnetResourceId string

@description('Required. Resource ID of the Cognitive Services Private DNS zone.')
param cognitiveServicesDnsZoneId string

@description('Required. Resource ID of the OpenAI Private DNS zone.')
param openAiDnsZoneId string

@description('Required. Resource ID of the AI Services Private DNS zone.')
param aiServicesDnsZoneId string

@description('Required. Resource ID of the Key Vault Private DNS zone.')
param keyVaultDnsZoneId string

@description('Required. Resource ID of the Blob Storage Private DNS zone.')
param blobStorageDnsZoneId string

@description('Required. Resource ID of the AI Search Private DNS zone.')
param searchDnsZoneId string

@description('Required. Resource ID of the Cosmos DB Private DNS zone.')
param cosmosDbDnsZoneId string

@description('Required. Principal ID of the managed identity for RBAC.')
param managedIdentityPrincipalId string

@description('Optional. AI model deployments to create (e.g., GPT-4o).')
param aiModelDeployments deploymentType[] = []

@description('Optional. Tags to apply to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

@description('Optional. Enable resource lock (CanNotDelete) on AI Foundry resources.')
param enableLock bool = false

@description('Optional. Custom project name for the AI Foundry project.')
param projectName string = ''

@description('Optional. Custom project display name.')
param projectDisplayName string = ''

@description('Optional. Custom project description.')
param projectDescription string = ''

// ─── AI Foundry (AVM Pattern Module) ────────────────────────────────────────

module aiFoundry 'br/public:avm/ptn/ai-ml/ai-foundry:0.2.0' = {
  name: 'ai-foundry-deployment'
  params: {
    baseName: baseName
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    includeAssociatedResources: true
    privateEndpointSubnetId: privateEndpointSubnetResourceId
    aiModelDeployments: aiModelDeployments
    lock: enableLock
      ? {
          kind: 'CanNotDelete'
          name: 'ai-foundry-lock'
        }
      : null
    aiFoundryConfiguration: {
      allowProjectManagement: true
      networking: {
        cognitiveServicesPrivateDnsZoneId: cognitiveServicesDnsZoneId
        openAiPrivateDnsZoneId: openAiDnsZoneId
        aiServicesPrivateDnsZoneId: aiServicesDnsZoneId
      }
      project: !empty(projectName)
        ? {
            name: projectName
            displayName: !empty(projectDisplayName) ? projectDisplayName : '${baseName} Project'
            desc: !empty(projectDescription) ? projectDescription : 'AI Foundry project for Copilot Studio scenarios.'
          }
        : null
      roleAssignments: [
        {
          principalId: managedIdentityPrincipalId
          principalType: 'ServicePrincipal'
          roleDefinitionIdOrName: 'Cognitive Services OpenAI User'
        }
        {
          principalId: managedIdentityPrincipalId
          principalType: 'ServicePrincipal'
          roleDefinitionIdOrName: 'Cognitive Services User'
        }
      ]
    }
    keyVaultConfiguration: {
      privateDnsZoneId: keyVaultDnsZoneId
      roleAssignments: [
        {
          principalId: managedIdentityPrincipalId
          principalType: 'ServicePrincipal'
          roleDefinitionIdOrName: 'Key Vault Secrets User'
        }
      ]
    }
    storageAccountConfiguration: {
      blobPrivateDnsZoneId: blobStorageDnsZoneId
      roleAssignments: [
        {
          principalId: managedIdentityPrincipalId
          principalType: 'ServicePrincipal'
          roleDefinitionIdOrName: 'Storage Blob Data Contributor'
        }
      ]
    }
    aiSearchConfiguration: {
      privateDnsZoneId: searchDnsZoneId
      roleAssignments: [
        {
          principalId: managedIdentityPrincipalId
          principalType: 'ServicePrincipal'
          roleDefinitionIdOrName: 'Search Index Data Contributor'
        }
      ]
    }
    cosmosDbConfiguration: {
      privateDnsZoneId: cosmosDbDnsZoneId
    }
  }
}

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Name of the AI Foundry (AI Services) account.')
output aiServicesName string = aiFoundry.outputs.aiServicesName

@description('Name of the AI Foundry project.')
output aiProjectName string = aiFoundry.outputs.aiProjectName

@description('Name of the deployed Key Vault.')
output keyVaultName string = aiFoundry.outputs.keyVaultName

@description('Name of the deployed Storage Account.')
output storageAccountName string = aiFoundry.outputs.storageAccountName

@description('Name of the deployed AI Search service.')
output aiSearchName string = aiFoundry.outputs.aiSearchName

@description('Name of the deployed Cosmos DB account.')
output cosmosDbName string = aiFoundry.outputs.cosmosAccountName

@description('Resource Group name.')
output resourceGroupName string = aiFoundry.outputs.resourceGroupName
