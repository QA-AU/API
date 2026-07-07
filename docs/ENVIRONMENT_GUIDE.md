# Environment Variable Guide

## Template Structure

Each project has one template per target environment:

```
environments/<team>/<project>/
├── qa.env.template.json
├── sit.env.template.json
└── prod.env.template.json
```

## Variable Sourcing

Each variable has a `source` field:

| Source | Meaning | Action |
|--------|---------|--------|
| `hardcoded` | Safe value, pre-filled | Copy as-is into your local env file |
| `vault` | Sensitive, placeholder only | Fetch from AWS Secrets Manager |

## Vault Secret Naming Convention

```
<team>/<project>/<environment>/<key-name>
```

Examples:
- `team-1/project-a/qa/api-key`
- `team-2/project-c/prod/base-url`

## Who Can Run Which Environment

| Environment | Contributor | SA (CI/CD) | WO |
|-------------|------------|------------|-----|
| QA | Local | Pipeline | Local |
| SIT | If approved | Pipeline | Local |
| Prod | Never | Pipeline only | Never |

## Postman Vault Integration (AWS Secrets Manager)

1. Open Postman → Vault → Settings → Connect AWS Secrets Manager
2. Enter IAM access key + secret key + region
3. For each vault secret: Link Vault → Enter Secret ARN
4. Reference in requests: `{{vault:api_key}}`
5. Postman fetches value at send time (cached 1hr)
