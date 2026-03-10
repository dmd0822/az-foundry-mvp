// ──────────────────────────────────────────────────────────────────────────────
// Module: Identity
// Deploys a user-assigned managed identity for workload authentication.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'identity'
metadata description = 'User-assigned managed identity for AI Foundry workload authentication and RBAC.'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Azure region for the managed identity.')
param location string

@description('Required. Name of the user-assigned managed identity.')
param identityName string

@description('Optional. Tags to apply to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

// ─── Managed Identity ────────────────────────────────────────────────────────

module managedIdentity 'br/public:avm/res/managed-identity/user-assigned-identity:0.4.1' = {
  name: 'managed-identity'
  params: {
    name: identityName
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
  }
}

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Resource ID of the managed identity.')
output identityResourceId string = managedIdentity.outputs.resourceId

@description('Principal ID (Object ID) of the managed identity.')
output identityPrincipalId string = managedIdentity.outputs.principalId

@description('Client ID of the managed identity.')
output identityClientId string = managedIdentity.outputs.clientId

@description('Name of the managed identity.')
output identityName string = managedIdentity.outputs.name
