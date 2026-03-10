using '../main.bicep'

// ─── Dev Environment Parameters ──────────────────────────────────────────────

// General
param location = 'eastus'
param environment = 'dev'
param baseName = 'aifoundry'
param tags = {
  CostCenter: 'AI-Platform'
  Owner: 'ai-platform-team'
}
param enableTelemetry = true

// Resource Group
param resourceGroupName = 'rg-ai-foundry-dev'

// Networking
param vnetAddressPrefixes = [
  '10.100.0.0/16'
]
param snetPrivateEndpointsCidr = '10.100.1.0/24'
param snetServicesCidr = '10.100.2.0/24'
param snetAgentsCidr = '10.100.3.0/27'

// Monitoring
param logRetentionInDays = 30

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
      capacity: 1
      name: 'Standard'
    }
  }
]
param enableAiFoundryLock = false
param aiProjectName = 'proj-copilot-dev'
param aiProjectDisplayName = 'Copilot Studio Dev'
param aiProjectDescription = 'Development project for Copilot Studio scenarios.'

// Policy
param allowedLocations = [
  'eastus'
]
param requiredTagNames = [
  'Environment'
  'CostCenter'
  'Owner'
]
