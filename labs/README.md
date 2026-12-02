# Lab Index

Copy `_template/` for each new lab.

## Phase 0 - Baseline (do first)
- [00-baseline](00-baseline/README.md) Sandbox guardrails: budget alerts, policy, tags, auto-shutdown, cleanup

## Phase 1 - Networking (priority 1)
- [N1](01-n1-vnets-subnets/README.md) VNets, subnets, public IPs (draft)
- N2 VNet peering and hub-and-spoke basics
- N3 NSGs, ASGs, effective rules
- N4 User-defined routes
- N5 Azure DNS and private DNS zones
- N6 Service endpoints vs private endpoints
- N7 Load Balancer and Application Gateway
- N8 VPN Gateway (site-to-site, point-to-site) - cost-sensitive, short sessions

## Phase 2 - Storage (priority 2)
- S1 Storage account, redundancy, encryption
- S2 Storage firewall, service endpoints, private endpoints
- S3 SAS tokens and stored access policies
- S4 Blob lifecycle, tiers, versioning, object replication
- S5 Azure Files, snapshots, soft delete, identity-based access
- S6 AzCopy and Storage Explorer

## Phase 3 - Monitor and Maintain (priority 3)
- M1 Azure Monitor metrics and diagnostic settings
- M2 Log Analytics and KQL
- M3 Alerts, action groups, alert processing rules
- M4 Azure Backup (VM and files)
- M5 Azure Site Recovery

## Phase 4 - Hybrid / DR mimic
- H1 Hub-and-spoke with a VPN-connected simulated on-prem site
- H2 Private DNS across hub and spokes
- H3 Central firewall and forced tunneling
- H4 Failover test and runbook
