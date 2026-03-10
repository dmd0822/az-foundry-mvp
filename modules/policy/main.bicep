// ──────────────────────────────────────────────────────────────────────────────
// Module: Policy
// Deploys Azure Policy assignments for governance guardrails at RG scope.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'policy'
metadata description = 'Azure Policy assignments for region restriction, required tags, and deny public IPs.'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Azure region for the policy assignment metadata.')
param location string

@description('Optional. List of allowed Azure regions for resources.')
param allowedLocations array = [
  'eastus'
]

@description('Optional. List of required tag names to enforce.')
param requiredTagNames array = [
  'Environment'
  'CostCenter'
  'Owner'
]

@description('Optional. Tags to apply to policy assignment resources.')
param tags object = {}

// ─── Built-in Policy Definition IDs ─────────────────────────────────────────

// "Allowed locations" - e5c20227-572b-4e13-9739-8bc1782e944f
var allowedLocationsPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c'

// "Require a tag on resources" - 871b6d14-10aa-478d-b466-cc659689ada8
var requireTagPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b466-cc659689ada8'

// "Not allowed resource types" - 6c112d4e-5bc7-47ae-a041-ea2d9dccd749
var notAllowedResourceTypesPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/6c112d4e-5bc7-47ae-a041-ea2d9dccd749'

// ─── Allowed Locations Policy ────────────────────────────────────────────────

resource allowedLocationsPolicy 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'policy-allowed-locations'
  location: location
  properties: {
    displayName: 'Restrict resource locations'
    description: 'Restricts deployments to the configured Azure regions.'
    policyDefinitionId: allowedLocationsPolicyId
    enforcementMode: 'Default'
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
    metadata: union(tags, {
      assignedBy: 'AI Foundry MVP'
    })
  }
}

// ─── Required Tags Policies ──────────────────────────────────────────────────

resource requireTagPolicies 'Microsoft.Authorization/policyAssignments@2024-04-01' = [
  for tagName in requiredTagNames: {
    name: 'policy-require-tag-${toLower(tagName)}'
    location: location
    properties: {
      displayName: 'Require tag: ${tagName}'
      description: 'Requires the "${tagName}" tag on all resources.'
      policyDefinitionId: requireTagPolicyId
      enforcementMode: 'Default'
      parameters: {
        tagName: {
          value: tagName
        }
      }
      metadata: union(tags, {
        assignedBy: 'AI Foundry MVP'
      })
    }
  }
]

// ─── Deny Public IP Addresses ────────────────────────────────────────────────

resource denyPublicIpPolicy 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'policy-deny-public-ip'
  location: location
  properties: {
    displayName: 'Deny public IP addresses'
    description: 'Prevents creation of public IP address resources to enforce private-only access.'
    policyDefinitionId: notAllowedResourceTypesPolicyId
    enforcementMode: 'Default'
    parameters: {
      listOfResourceTypesNotAllowed: {
        value: [
          'Microsoft.Network/publicIPAddresses'
        ]
      }
    }
    metadata: union(tags, {
      assignedBy: 'AI Foundry MVP'
    })
  }
}
