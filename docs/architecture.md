# Architecture and design decisions

## Address plan

| Network | CIDR | Purpose |
|---|---:|---|
| Hub | 10.0.0.0/16 | Shared security and management services |
| Azure Firewall subnet | 10.0.0.0/26 | Required dedicated firewall subnet |
| Azure Bastion subnet | 10.0.0.64/26 | Required dedicated Bastion subnet |
| Shared services | 10.0.1.0/24 | Future DNS, monitoring, or management workloads |
| Production spoke | 10.1.0.0/16 | Three-tier workload |
| Web | 10.1.1.0/24 | HTTPS entry tier |
| App | 10.1.2.0/24 | Application tier on TCP 8080 |
| Data | 10.1.3.0/24 | Database/private-endpoint tier |
| Non-production spoke | 10.2.0.0/16 | Isolated workload environment |

## Traffic rules

- Internet clients may reach only the web subnet on TCP 443.
- The web tier may reach the app tier on TCP 8080.
- The app tier may reach the data tier on TCP 1433.
- SSH is allowed only from the hub address space, supporting Bastion-based administration.
- Production and non-production spokes are not peered directly. VNet peering is non-transitive, so spoke-to-spoke traffic needs a hub routing/security service and explicit routes if ever required.
- When Azure Firewall is enabled, each spoke receives a default route to the firewall private IP. Firewall policy allows outbound HTTPS from the spokes.

## Private access

The storage account disables public network access and blob public access. Its blob private endpoint sits in the data subnet. The `privatelink.blob.core.windows.net` Private DNS zone is linked to the hub and both spokes, so clients inside the lab resolve the private endpoint address.

## Cost controls

Azure Firewall, Bastion, and test VMs are disabled by default. Enable them only for validation sessions, then remove the resource group or redeploy without those options. Always set a budget alert before experimenting.
