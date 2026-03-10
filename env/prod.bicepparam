using '../main.bicep'

// ─── Prod Environment Parameters ─────────────────────────────────────────────

// General
param location = 'eastus'
param environment = 'prod'
param baseName = 'aifoundry'
param tags = {
  CostCenter: 'AI-Platform'
  Owner: 'ai-platform-team'
}
param enableTelemetry = true

// Resource Group
param resourceGroupName = 'rg-ai-foundry-prod'

// Networking
param vnetAddressPrefixes = [
  '10.200.0.0/16'
]
param snetPrivateEndpointsCidr = '10.200.1.0/24'
param snetServicesCidr = '10.200.2.0/24'
param snetAgentsCidr = '10.200.3.0/27'

// Monitoring
param logRetentionInDays = 365

// AI Foundry
param aiModelDeployments = [
  {
    model: {
      format: 'OpenAI'
      name: 'gpt-4o'
      version: '2024-11-20'
    }
    name: 'gpt-4o'
    sku: {
      capacity: 10
      name: 'Standard'
    }
  }
]
param enableAiFoundryLock = true
param aiProjectName = 'proj-copilot-prod'
param aiProjectDisplayName = 'Copilot Studio Production'
param aiProjectDescription = 'Production project for Copilot Studio scenarios.'

// Policy
param allowedLocations = [
  'eastus'
]
param requiredTagNames = [
  'Environment'
  'CostCenter'
  'Owner'
]
