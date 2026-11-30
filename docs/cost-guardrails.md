# Cost Guardrails (corporate sandbox)

Goal: keep spend as low as possible and never leave billable resources running.

## One-time setup (Phase 0)
- [ ] Dedicated lab subscription or resource-group scope agreed with the sandbox owner.
- [ ] **Budget** at the lab scope with alerts at 50%, 80%, 100% (actual) and 100% (forecast), emailing the owner plus a manager-approved distribution list.
- [ ] **Action group** wired to the budget (email, optionally Teams).
- [ ] **Azure Policy** at the lab scope: allowed regions (e.g. eastus2, centralus), allowed VM SKUs (small B-series), require tags.
- [ ] **Required tags** on every resource group: `Owner`, `Purpose=lab`, `Lab=<id>`, `AutoDelete=true`.
- [ ] **VM auto-shutdown** on every lab VM (nightly), plus a deallocate script.
- [ ] **Cleanup script** that lists everything tagged `Purpose=lab` and anything older than N days.

## Per-lab rules
1. One resource group per lab. Destroy it when the session ends unless the next lab depends on it.
2. Stop/deallocate VMs (stopped-from-inside-the-OS still bills compute).
3. Know the always-on cost drivers before you deploy: VPN/ExpressRoute gateways, Azure Firewall, Bastion, Application Gateway, NAT Gateway, Premium disks, Log Analytics ingestion, Backup vault storage. Deploy these late in a session and delete them at the end.
4. Use Basic/Standard SKUs and the smallest sizes unless the lab needs more.
5. Use the Azure pricing calculator and `terraform plan` before every apply.

## Friday checklist
- [ ] Run cleanup / residue script
- [ ] Check Cost Management for the week
- [ ] Confirm budget alerts still firing to the right people
