# Postman API Testing Framework

Multi-workspace API testing framework with RBAC, credential isolation, and CI/CD automation.

## Structure

```
collections/           → Postman collection JSON files (per team, per project)
environments/          → Environment templates ONLY (no secret values)
newman/                → Newman runner config and dependencies
test-results/          → CI/CD test output (per project, per environment)
docs/                  → Setup guides, RBAC docs, environment guide
.github/workflows/     → GitHub Actions CI/CD pipelines
```

## Quick Start (Contributors)

1. Clone this repo
2. Read `docs/CREDENTIAL_SETUP.md`
3. Copy the relevant environment template for your project
4. Fill in your personal credentials (hardcoded values are pre-filled, vault values need fetching)
5. Run tests locally with Newman
6. Push collection changes via feature branch + PR

## RBAC Roles

| Role | Scope | Access |
|------|-------|--------|
| Admin | Org-wide | Team management, integrations, SSO |
| Auditor | Org-wide | Read-only across all workspaces |
| Secrets Manager | Org-wide | Vault custodian, credential rotation |
| Workspace Owner | Per workspace | Collections, Git, CI/CD, team leadership |
| Contributor | Per workspace | Write/test/PR in own workspace |
| Viewer | Per workspace | Read-only in own workspace |
| Service Account | Per workspace | CI/CD execution bot |

## Environment Templates

Templates document variable names and sourcing:
- `"source": "hardcoded"` → Value is safe, use as-is
- `"source": "vault"` → Placeholder only, fetch from AWS Secrets Manager

See `docs/ENVIRONMENT_GUIDE.md` for details.
