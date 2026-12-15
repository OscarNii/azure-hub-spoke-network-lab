# Secure Azure Hub-and-Spoke Network Lab

A hands-on Azure networking lab by **Emmanuel Oscar Sowah Jnr**, designed to practise AZ-700 core networking, segmentation, private access, and infrastructure as code.

![Hub-and-spoke architecture](assets/architecture.svg)

## What this lab builds

- **Hub VNet** `10.0.0.0/16` with dedicated Azure Firewall and Azure Bastion subnets plus a shared-services subnet.
- **Production spoke** `10.1.0.0/16` segmented into web, application, and data subnets.
- **Non-production spoke** `10.2.0.0/16` with an isolated workload subnet.
- VNet peering between the hub and each spoke. Spokes do not peer directly with each other.
- NSGs enforcing tier-to-tier traffic: Internet → web on HTTPS, web → app on TCP 8080, app → data on TCP 1433.
- Private DNS zone `corp.lab.internal` linked to all VNets.
- Secure storage account with public network access disabled and a **private endpoint** in the data subnet.
- Log Analytics workspace for monitoring evidence.
- Optional Azure Firewall, Azure Bastion, and Linux test VMs. These are **off by default** to control cost.

## Cost and safety

The default deployment avoids the most expensive always-on components. Azure Firewall, Bastion, and VMs are opt-in parameters. Review the WhatIf output and Azure pricing before deploying, set a budget alert, and delete the resource group after validation.

Nothing in this repository contains production addresses or credentials.

## Repository layout

```text
infra/main.bicep          Hub/spoke network, NSGs, DNS, private endpoint, optional services
scripts/deploy.ps1        WhatIf preview + explicit confirmation before deployment
scripts/validate.ps1      Read-only checks for peering, NSGs, DNS and private endpoint
scripts/cleanup.ps1       Guarded resource-group deletion
docs/architecture.md      Design decisions and traffic flows
docs/validation.md        Test checklist and evidence to capture
data/topology.json        Machine-readable topology model
assets/architecture.svg   Architecture diagram
```

## Deploy

Prerequisites: Azure subscription, Azure CLI or Az PowerShell, and permission to create resources in a new resource group.

```powershell
./scripts/deploy.ps1 -Location westeurope
```

Optional components:

```powershell
./scripts/deploy.ps1 -Location westeurope -DeployFirewall -DeployBastion
./scripts/deploy.ps1 -Location westeurope -DeployTestVms -SshPublicKey "ssh-ed25519 AAAA..."
```

The script always runs a WhatIf preview first and requires typing `yes` before deployment.

## Validate

```powershell
./scripts/validate.ps1
```

Then work through `docs/validation.md` and capture screenshots/CLI output for the case study.

## Clean up

```powershell
./scripts/cleanup.ps1
```

Cleanup asks you to type the resource-group name before deleting anything.

## Learning outcomes

- Hub-and-spoke topology and non-transitive VNet peering
- Subnet segmentation and least-privilege NSG design
- User-defined routes through a central firewall
- Azure Bastion for private VM administration
- Private endpoints and Private DNS resolution
- Bicep parameters, conditions, outputs, and safe deployment workflows
