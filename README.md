# Azure AI Foundry Landing Zone MVP

A modular, private-by-design Azure AI Foundry landing zone deployed with Bicep and [Azure Verified Modules (AVM)](https://azure.github.io/Azure-Verified-Modules/). This MVP establishes a governed foundation for Copilot Studio scenarios in a single-region (East US) deployment.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│  Subscription                                                    │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │  Resource Group (rg-ai-foundry-{env})                      │  │
│  │                                                            │  │
│  │  ┌──────────────────────────────────────────────────────┐  │  │
│  │  │  Spoke VNet                                          │  │  │
│  │  │  ┌────────────────┐ ┌───────────┐ ┌──────────────┐  │  │  │
│  │  │  │ snet-private-  │ │ snet-     │ │ snet-agents  │  │  │  │
│  │  │  │ endpoints      │ │ services  │ │              │  │  │  │
│  │  │  │ (+ NSG)        │ │ (+ NSG)   │ │ (+ NSG)      │  │  │  │
│  │  │  └────────────────┘ └───────────┘ └──────────────┘  │  │  │
│  │  └──────────────────────────────────────────────────────┘  │  │
│  │                                                            │  │
│  │  ┌─────────────────────────────────────────────────────┐   │  │
│  │  │  AI Foundry (AVM Pattern Module)                    │   │  │
│  │  │  ┌──────────┐ ┌──────────┐ ┌──────────────────┐    │   │  │
│  │  │  │ AI Hub   │ │ Project  │ │ Key Vault (PE)   │    │   │  │
│  │  │  └──────────┘ └──────────┘ └──────────────────┘    │   │  │
│  │  │  ┌──────────┐ ┌──────────┐ ┌──────────────────┐    │   │  │
│  │  │  │ Storage  │ │ AI Search│ │ Cosmos DB (PE)   │    │   │  │
│  │  │  │ (PE)     │ │ (PE)     │ │                  │    │   │  │
│  │  │  └──────────┘ └──────────┘ └──────────────────┘    │   │  │
│  │  └─────────────────────────────────────────────────────┘   │  │
│  │                                                            │  │
│  │  ┌──────────────┐ ┌──────────────┐ ┌────────────────┐     │  │
│  │  │ Log Analytics│ │ Managed      │ │ Azure Policy   │     │  │
│  │  │ Workspace    │ │ Identity     │ │ Assignments    │     │  │
│  │  └──────────────┘ └──────────────┘ └────────────────┘     │  │
│  │                                                            │  │
│  │  Private DNS Zones (7 zones linked to VNet)                │  │
│  └────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Key Design Principles

- **Private-by-default** — All services behind Private Endpoints with Private DNS; no public network access
- **AVM-first** — Azure Verified Modules for quality, consistency, and Microsoft support
- **Modular** — Each concern (networking, DNS, monitoring, identity, AI, policy) is a separate composable module
- **Configurable** — Per-environment parameter files; no hardcoded values
- **Enterprise-ready** — Tags, RBAC, policy, diagnostics, and resource locks from day one
- **Hub-spoke compatible** — Spoke VNet designed for external peering to an existing hub (ExpressRoute/VPN)

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) v2.64+
- [Bicep CLI](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/install) v0.30+
- An Azure subscription with `Contributor` + `User Access Administrator` roles
- An existing hub VNet (for peering — managed externally)
- Okta-federated Microsoft Entra ID tenant (for identity)

## Repository Structure

```
├── bicepconfig.json                    # Bicep configuration & linting rules
├── main.bicep                          # Subscription-scoped orchestrator
├── modules/
│   ├── networking/main.bicep           # Spoke VNet + NSGs + subnets
│   ├── dns/main.bicep                  # Private DNS zones + VNet links
│   ├── monitoring/main.bicep           # Log Analytics workspace
│   ├── identity/main.bicep             # User-assigned managed identity
│   ├── ai-foundry/main.bicep           # AI Foundry Hub + Project (AVM pattern)
│   └── policy/main.bicep               # Azure Policy assignments
└── env/
    ├── dev.bicepparam                  # Dev environment parameters
    └── prod.bicepparam                 # Prod environment parameters
```

## Deployment

### Deploy Dev Environment

```bash
az login
az account set --subscription "<subscription-id>"

az deployment sub create \
  --location eastus \
  --template-file main.bicep \
  --parameters env/dev.bicepparam
```

### Deploy Prod Environment

```bash
az deployment sub create \
  --location eastus \
  --template-file main.bicep \
  --parameters env/prod.bicepparam
```

### Validate Without Deploying

```bash
az deployment sub what-if \
  --location eastus \
  --template-file main.bicep \
  --parameters env/dev.bicepparam
```

## Azure Resources Deployed

| Resource | Module | AVM Source |
|---|---|---|
| Spoke Virtual Network | `modules/networking` | `avm/res/network/virtual-network` |
| Network Security Groups (3) | `modules/networking` | `avm/res/network/network-security-group` |
| Private DNS Zones (7) | `modules/dns` | `avm/res/network/private-dns-zone` |
| Log Analytics Workspace | `modules/monitoring` | `avm/res/operational-insights/workspace` |
| User-Assigned Managed Identity | `modules/identity` | `avm/res/managed-identity/user-assigned-identity` |
| AI Foundry Hub + Project | `modules/ai-foundry` | `avm/ptn/ai-ml/ai-foundry` |
| Key Vault (via AI Foundry) | `modules/ai-foundry` | (included in pattern) |
| Storage Account (via AI Foundry) | `modules/ai-foundry` | (included in pattern) |
| AI Search (via AI Foundry) | `modules/ai-foundry` | (included in pattern) |
| Cosmos DB (via AI Foundry) | `modules/ai-foundry` | (included in pattern) |
| Azure Policy Assignments (3) | `modules/policy` | Native Bicep |

## Governance Guardrails

- **Allowed locations:** Restricted to configured regions (default: East US)
- **Required tags:** `Environment`, `CostCenter`, `Owner` enforced via policy
- **Deny public IPs:** Policy prevents creation of public IP resources in the resource group

## Observability

- **Log Analytics Workspace** deployed as central collection point for Azure Monitor data
- **Diagnostic settings** enabled across deployed resources
- **Splunk integration** via Azure Monitor Data Export rules or [Splunk Add-on for Microsoft Azure](https://splunkbase.splunk.com/app/3110) — configured externally
- **Cost visibility** via consistent resource tagging and Cloudability integration

## Identity & Access

- **User-assigned managed identity** for workload authentication and service-to-service access
- **RBAC assignments** configured via module parameters (Cognitive Services OpenAI User, Storage Blob Data Contributor, etc.)
- **Entra ID only** — local authentication disabled on AI Foundry (`disableLocalAuth: true`)
- **Okta federation** — tenant-level configuration; not managed by this template

## Hub-Spoke Connectivity

The spoke VNet is designed with non-overlapping address spaces. VNet peering to the hub (which provides ExpressRoute/VPN connectivity to AWS and on-premises) is managed externally by the platform team.

## Model Readiness

AI model deployments (e.g., GPT-4o) are configured via the `aiModelDeployments` parameter. For model evaluation:

1. Use AI Foundry's built-in evaluation capabilities within the deployed Project
2. Define acceptance criteria in the Project's evaluation pipeline
3. Control updates by modifying the model deployment parameters and redeploying

## License

See [LICENSE](./LICENSE).