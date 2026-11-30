# Azure Admin Lab

A hands-on lab for strengthening Azure administration skills (AZ-104) and growing toward Azure architecture (AZ-305). Every lab is done four ways where practical: **Portal -> Azure PowerShell (Az module) -> Terraform -> Bicep**.

> **Sanitized by design.** No real tenant IDs, subscription IDs, IP ranges, secrets, or employer details belong in this repo. Use placeholders (`<subscription-id>`) and RFC 5737 / example ranges. See [`docs/sanitization.md`](docs/sanitization.md).

## Goals
1. Close gaps found on the AZ-104 score report: **Storage, Virtual Networking, Monitor & Maintain**.
2. Build fluency in Terraform, Bicep and Azure PowerShell.
3. Grow the labs into a hybrid hub-and-spoke environment that mimics a primary / DR / Azure-failover design.
4. Prepare for AZ-305.

## Layout
| Path | Purpose |
|---|---|
| `docs/` | Study plan, cost guardrails, sanitization rules |
| `labs/` | One folder per lab, each with README, `portal.md`, `powershell/`, `terraform/`, `bicep/` |
| `modules/` | Reusable Terraform modules and Bicep modules |
| `scripts/` | Helper scripts (budget alerts, cleanup, context checks) |
| `.github/workflows/` | Validation (fmt, validate, PSScriptAnalyzer) - added in Phase 5 |

## Resources used
- Lab Desk / AZ-104 Complete Learning Environment (Jamonygr): https://jamonygr.github.io/az104-azure-administrator-labs/
- Azure From Zero To Hero (Terraform + PowerShell): https://github.com/Jamonygr/Azure-From-Zero-To-Hero
- Microsoft AZ-104 labs: https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/

See [`docs/study-plan.md`](docs/study-plan.md) and [`docs/cost-guardrails.md`](docs/cost-guardrails.md) before deploying anything.
