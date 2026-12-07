# Lab 00 - Sandbox Baseline

**Exam domains:** Identity and Governance (policy, tags, cost management); Monitor and Maintain (activity log, alerts)
**Estimated time:** 4 to 6 hours across week 1
**Cost note:** The baseline itself is effectively free (budget, policy, tags). The only billable pieces are the state storage account (cents per month) and the Log Analytics workspace if you enable it.

> **Status: draft, not yet run.** Review every `what-if` / `terraform plan` before applying. Start policies in audit mode (`DoNotEnforce`), confirm they behave, then enforce.

## Objective
Put guardrails on a fresh lab subscription before building anything, so a mistake costs little and nothing is left running:

| Guardrail | Why |
|---|---|
| Monthly budget with alerts at 50, 80, 100 percent (actual) and 100 percent (forecast) | Early warning. Budgets alert; they do not stop spending |
| Policy: allowed regions | Keep resources in the intended regions |
| Policy: allowed VM sizes | Block large, expensive SKUs |
| Policy: required tags on resource groups (`Owner`, `Purpose`, `Lab`, `AutoDelete`) | Make cleanup and cost tracking possible |
| VM auto-shutdown | Stopped VMs do not bill compute |
| Cleanup scripts | Find and remove forgotten resources |

The same baseline is built four ways: Portal, Azure PowerShell, Terraform, Bicep. Pick one for the real subscription; do the others on a throwaway subscription or only run `what-if` / `plan`.

## Prerequisites
- A subscription in the lab tenant where you hold Owner. Sign in with the tenant explicitly:
  - `Connect-AzAccount -Tenant <tenant-id> -Subscription <subscription-id>`
  - `az login --tenant <tenant-id>`
- PowerShell 7, Az module, Azure CLI, Bicep, Terraform
- Placeholders used in this repo: `<tenant-id>`, `<subscription-id>`, `<alert-email>`. Never commit real values.

## Steps
1. **Portal** - `portal.md`
2. **Azure PowerShell** - `.\powershell`
3. **Terraform** - `.\terraform`
4. **Bicep** - `.\bicep`

Suggested order of work: Portal first to see each setting, then PowerShell, then compare with the Bicep template, then the Terraform plan.

## Verification
- [ ] `Get-AzContext` shows the lab tenant and subscription
- [ ] Budget `lab-monthly-budget` exists with 4 notifications
- [ ] 6 policy assignments exist (locations, VM sizes, 4 tag assignments)
- [ ] Creating a resource group without the required tags is flagged (audit) or denied (enforce)
- [ ] Creating a VM in a disallowed region or size is flagged or denied
- [ ] `powershell/Get-LabResidue.ps1` runs and shows what is left

## Teardown
The baseline stays. To remove it:
- PowerShell: `Remove-AzPolicyAssignment` for each `lab-*` assignment; delete the budget with `Invoke-AzRestMethod -Method DELETE`.
- Terraform: `terraform destroy`.
- Bicep: delete the assignments and budget by name.

## What I got wrong / lessons learned
-While effective, the portal can be incredibly time consuming. For a one-off, the portal is fine. For quicker, repeatable deployments, using Infrastructure-as-Code (IaC) is much quicker, provided the code is dialed in. While both Bicep and Terraform have a learning curve, Bicep seems simpler while Terraform seems more extendable to non-Microsoft infrastructure.

## Notes
- Policy assignments can take a few minutes to take effect.
- Budget alerts can arrive hours after the threshold is crossed. They are a warning, not a limit.
- Keep the Terraform state storage account in its own resource group that is never auto-deleted.
