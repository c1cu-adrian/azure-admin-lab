# Sanitization Rules

This repo is public. Before every commit:
- No subscription IDs, tenant IDs, object IDs, tenant domains, or real email addresses.
- No real IP ranges, hostnames, or site names. Use example ranges and generic names (`site-a`, `site-b`, `hub`, `spoke1`).
- No employer-identifying information or screenshots showing it.
- No secrets, keys, SAS tokens, passwords, or state files.
- Keep inputs in untracked `*.tfvars` / environment variables; commit only `*.tfvars.example`.
- Run a secret scan before pushing.
