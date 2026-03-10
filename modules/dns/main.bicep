// ──────────────────────────────────────────────────────────────────────────────
// Module: Private DNS
// Deploys Private DNS zones and links them to the spoke VNet for PE resolution.
// ──────────────────────────────────────────────────────────────────────────────

metadata name = 'dns'
metadata description = 'Private DNS zones for Private Endpoint name resolution.'

// ─── Parameters ──────────────────────────────────────────────────────────────

@description('Required. Resource ID of the spoke VNet to link DNS zones to.')
param vnetResourceId string

@description('Optional. Tags to apply to all resources.')
param tags object = {}

@description('Optional. Enable telemetry for AVM modules.')
param enableTelemetry bool = true

// ─── DNS Zone Definitions ────────────────────────────────────────────────────

var dnsZones = [
  'privatelink.cognitiveservices.azure.com'
  'privatelink.openai.azure.com'
  'privatelink.services.ai.azure.com'
  'privatelink.vaultcore.azure.net'
  #disable-next-line no-hardcoded-env-urls // Private DNS zone names must use exact domain names
  'privatelink.blob.core.windows.net'
  'privatelink.search.windows.net'
  'privatelink.documents.azure.com'
]

// ─── DNS Zones ───────────────────────────────────────────────────────────────

module privateDnsZones 'br/public:avm/res/network/private-dns-zone:0.7.1' = [
  for (zone, index) in dnsZones: {
    name: 'dns-${replace(zone, '.', '-')}'
    params: {
      name: zone
      tags: tags
      enableTelemetry: enableTelemetry
      virtualNetworkLinks: [
        {
          virtualNetworkResourceId: vnetResourceId
          registrationEnabled: false
        }
      ]
    }
  }
]

// ─── Outputs ─────────────────────────────────────────────────────────────────

@description('Resource ID of the Cognitive Services Private DNS zone.')
output cognitiveServicesDnsZoneId string = privateDnsZones[0].outputs.resourceId

@description('Resource ID of the OpenAI Private DNS zone.')
output openAiDnsZoneId string = privateDnsZones[1].outputs.resourceId

@description('Resource ID of the AI Services Private DNS zone.')
output aiServicesDnsZoneId string = privateDnsZones[2].outputs.resourceId

@description('Resource ID of the Key Vault Private DNS zone.')
output keyVaultDnsZoneId string = privateDnsZones[3].outputs.resourceId

@description('Resource ID of the Blob Storage Private DNS zone.')
output blobStorageDnsZoneId string = privateDnsZones[4].outputs.resourceId

@description('Resource ID of the AI Search Private DNS zone.')
output searchDnsZoneId string = privateDnsZones[5].outputs.resourceId

@description('Resource ID of the Cosmos DB Private DNS zone.')
output cosmosDbDnsZoneId string = privateDnsZones[6].outputs.resourceId
