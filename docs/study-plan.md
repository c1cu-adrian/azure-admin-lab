# Study Plan

**Cadence:** 10 hours/week = 2 hours/day, Monday-Friday. Start: Tuesday 2026-12-01.
**AZ-305 deadline:** within 18 months of the AZ-104 pass (by ~May 2028). Target sitting: Q1 2028, leaving a retake buffer.

AZ-104 score report (2026-11-19, score 750 / 700 to pass) - weakest domains, in priority order:
1. Implement and Manage Virtual Networking (~77%, felt weakest)
2. Implement and Manage Storage (~75%)
3. Monitor and Maintain Azure Resources (~75%)

Section results are only a rough guide, so all five domains get a refresh pass.

| Phase | Weeks | Focus | Output |
|---|---|---|---|
| 0 - Foundations | 1 (Dec 1-4, 8 h) | Sandbox guardrails, budget alerts, tooling, repo conventions | `docs/cost-guardrails.md` implemented, tools installed |
| 1 - Networking | 2-5 (from Dec 7) | VNets, peering, NSG/ASG, UDR, Azure DNS and private DNS, service vs private endpoints, Load Balancer, App Gateway, VPN Gateway | Labs N1-N8 in all four forms |
| 2 - Storage | 6-9 (from Jan 4) | Redundancy, firewalls, SAS, lifecycle, Azure Files, replication, AzCopy, Storage Explorer | Labs S1-S6 |
| 3 - Monitor & Maintain | 10-12 (from Feb 1) | Azure Monitor, Log Analytics, KQL, alerts and action groups, Backup, Site Recovery | Labs M1-M5 |
| 4 - Hybrid / DR mimic | 13-20 (from Feb 22) | Hub-and-spoke, simulated on-prem site, S2S VPN, private DNS, firewall, failover test | Reference build (Terraform + Bicep) |
| 5 - Automation | 21-24 (from Apr 19) | Terraform modules, remote state, GitHub Actions, PowerShell module practice, refresh of Identity and Compute | CI-validated repo |
| 6 - AZ-305 | ~mid-2027 to Q1 2028 | AZ-305 Learn path using the redesign as the case study, practice exams | Exam booked and passed |

## Weekly rhythm (2 h/day)
- Mon-Wed: lab work (build, break, fix).
- Thu: redo the lab in Terraform or Bicep.
- Fri: write up the lab, run the destroy script, review cost.

## Definition of done for each lab
- [ ] Done in the Portal, then Az PowerShell, then Terraform or Bicep
- [ ] README has objective, exam-domain mapping, cost note, teardown steps
- [ ] Nothing left running (`scripts/Get-LabResidue.ps1`)
- [ ] Nothing sensitive committed
