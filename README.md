# API Testing Framework

Multi-workspace Postman API testing framework with RBAC, credential isolation, and CI/CD.

## Structure

```
API/
├── <domain-subteam>/              ← One per Postman workspace
│   ├── <project>/                 ← One per contributor project
│   │   ├── collections/           ← Postman collections by feature
│   │   │   ├── feature-x/
│   │   │   └── shared/
│   │   ├── environments/          ← Templates only (no secrets)
│   │   ├── newman/                ← Runner config
│   │   ├── test-results/          ← CI/CD output
│   │   ├── docs/                  ← Setup guides
│   │   └── .github/workflows/    ← CI/CD pipeline
│   └── README.md
```

## Navigation

```
API / <domain-subteam> / <project> / collections / <feature> / collection.json
```

## Adding a New Workspace

```bash
./create-workspace.sh <domain-subteam> <project-1> [project-2] ...
```

Examples:
```bash
./create-workspace.sh integrations-qa project-alpha project-beta
./create-workspace.sh sap-qa project-sap-orders project-sap-inventory
./create-workspace.sh salesforce-dev project-sf-webhooks
```

## RBAC Roles

| Role | Scope | Access |
|------|-------|--------|
| Admin | Org-wide | Team management, SSO |
| Auditor | Org-wide | Read-only all workspaces |
| Secrets Manager | Org-wide | Vault custodian |
| Workspace Owner | Per domain-subteam | Collections, Git, CI/CD, team lead |
| Contributor | Per domain-subteam | Write/test/PR in own workspace |
| Viewer | Per domain-subteam | Read-only in own workspace |
| Service Account | Per domain-subteam | CI/CD bot |

## Credential Management

- `"source": "hardcoded"` → Value is safe, use as-is
- `"source": "vault"` → Fetch from AWS Secrets Manager
- Vault credentials configured via Postman Vault integration
- Never stored in environment files or collections
