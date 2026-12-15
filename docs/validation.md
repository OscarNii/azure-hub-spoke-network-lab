# Validation checklist

Capture evidence for each item before writing the LinkedIn/GitHub case study.

## Deployment

- [ ] WhatIf output reviewed before deployment
- [ ] Resource group contains hub, production spoke, and non-production spoke
- [ ] All four peerings show `Connected`
- [ ] No direct peering exists between production and non-production

## Segmentation

- [ ] Web NSG allows Internet → TCP 443 only
- [ ] App NSG allows web subnet → TCP 8080
- [ ] Data NSG allows app subnet → TCP 1433
- [ ] SSH rules allow hub traffic only
- [ ] Optional test VM in web can reach app on 8080 when a listener is running
- [ ] Optional test VM cannot reach data directly on 1433

## Private endpoint and DNS

- [ ] Storage `PublicNetworkAccess` is `Disabled`
- [ ] Storage `AllowBlobPublicAccess` is `false`
- [ ] Private endpoint provisioning state is `Succeeded`
- [ ] From a lab VM, storage FQDN resolves to a `10.1.3.x` private address
- [ ] From outside the VNet, public storage access is denied

## Optional firewall and Bastion

- [ ] Spoke route tables show `0.0.0.0/0` → firewall private IP
- [ ] Outbound HTTPS from a spoke succeeds through Azure Firewall
- [ ] Bastion connects to a test VM without a VM public IP

## Cleanup

- [ ] Evidence saved outside Azure
- [ ] Resource group deleted
- [ ] Azure Cost Management checked after deletion
