// ──────────────────────────────────────────────────────────────────────────────
// Module: Networking
// Deploys spoke VNet with subnets and NSGs using Azure Verified Modules.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'networking'
metadata description = 'Spoke VNet with subnets and NSGs for the AI Foundry landing zone.'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Azure region for all networking resources.')
param location string

@description('Required. Name of the spoke virtual network.')
param vnetName string

@description('Required. Address prefixes for the spoke VNet.')
param vnetAddressPrefixes array

@description('Required. CIDR for the private endpoints subnet.')
param snetPrivateEndpointsCidr string

@description('Required. CIDR for the platform services subnet.')
param snetServicesCidr string

@description('Required. CIDR for the AI agent services subnet.')
param snetAgentsCidr string

@description('Optional. Tags to apply to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

// ─── NSGs ────────────────────────────────────────────────────────────────────

module nsgPrivateEndpoints 'br/public:avm/res/network/network-security-group:0.5.1' = {
  name: 'nsg-snet-private-endpoints'
  params: {
    name: 'nsg-snet-private-endpoints'
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    securityRules: [
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

module nsgServices 'br/public:avm/res/network/network-security-group:0.5.1' = {
  name: 'nsg-snet-services'
  params: {
    name: 'nsg-snet-services'
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    securityRules: [
      {
        name: 'AllowVnetInbound'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationPortRange: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

module nsgAgents 'br/public:avm/res/network/network-security-group:0.5.1' = {
  name: 'nsg-snet-agents'
  params: {
    name: 'nsg-snet-agents'
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    securityRules: [
      {
        name: 'AllowVnetInbound'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourceAddressPrefix: 'VirtualNetwork'
          sourcePortRange: '*'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationPortRange: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

// ─── VNet ────────────────────────────────────────────────────────────────────

module vnet 'br/public:avm/res/network/virtual-network:0.5.2' = {
  name: 'vnet-spoke'
  params: {
    name: vnetName
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    addressPrefixes: vnetAddressPrefixes
    subnets: [
      {
        name: 'snet-private-endpoints'
        addressPrefix: snetPrivateEndpointsCidr
        networkSecurityGroupResourceId: nsgPrivateEndpoints.outputs.resourceId
      }
      {
        name: 'snet-services'
        addressPrefix: snetServicesCidr
        networkSecurityGroupResourceId: nsgServices.outputs.resourceId
      }
      {
        name: 'snet-agents'
        addressPrefix: snetAgentsCidr
        networkSecurityGroupResourceId: nsgAgents.outputs.resourceId
        delegation: 'Microsoft.App/environments'
      }
    ]
  }
}

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Resource ID of the spoke VNet.')
output vnetResourceId string = vnet.outputs.resourceId

@description('Name of the spoke VNet.')
output vnetName string = vnet.outputs.name

@description('Resource ID of the private endpoints subnet.')
output snetPrivateEndpointsResourceId string = vnet.outputs.subnetResourceIds[0]

@description('Resource ID of the services subnet.')
output snetServicesResourceId string = vnet.outputs.subnetResourceIds[1]

@description('Resource ID of the agents subnet.')
output snetAgentsResourceId string = vnet.outputs.subnetResourceIds[2]
