// ──────────────────────────────────────────────────────────────────────────────
// Module: Monitoring
// Deploys a Log Analytics workspace for centralized observability.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'monitoring'
metadata description = 'Log Analytics workspace for Azure Monitor data collection and Splunk forwarding.'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Azure region for the workspace.')
param location string

@description('Required. Name of the Log Analytics workspace.')
param workspaceName string

@description('Optional. Data retention period in days.')
@minValue(30)
@maxValue(730)
param retentionInDays int = 90

@description('Optional. SKU for the Log Analytics workspace.')
@allowed([
  'CapacityReservation'
  'Free'
  'LACluster'
  'PerGB2018'
  'PerNode'
  'Premium'
  'Standalone'
  'Standard'
])
param skuName string = 'PerGB2018'

@description('Optional. Tags to apply to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

// ─── Log Analytics Workspace ─────────────────────────────────────────────────

module logAnalytics 'br/public:avm/res/operational-insights/workspace:0.9.1' = {
  name: 'log-analytics-workspace'
  params: {
    name: workspaceName
    location: location
    tags: tags
    enableTelemetry: enableTelemetry
    skuName: skuName
    dataRetention: retentionInDays
  }
}

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Resource ID of the Log Analytics workspace.')
output workspaceResourceId string = logAnalytics.outputs.resourceId

@description('Name of the Log Analytics workspace.')
output workspaceName string = logAnalytics.outputs.name

@description('Workspace ID (GUID) of the Log Analytics workspace.')
output workspaceId string = logAnalytics.outputs.logAnalyticsWorkspaceId
