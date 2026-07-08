# Environment Guide - salesforce-qa/project-sf-accounts

## Templates

```
environments/
├── qa.env.template.json
├── sit.env.template.json
└── prod.env.template.json
```

## Variable Sourcing

| Source | Meaning | Action |
|--------|---------|--------|
| hardcoded | Safe value, pre-filled | Copy as-is |
| vault | Sensitive placeholder | Fetch from AWS Secrets Manager |

## Vault Naming: `salesforce-qa/project-sf-accounts/<env>/<key>`

## Who Runs What

| Env | Contributor | SA | WO |
|-----|-----------|-----|-----|
| QA | Local | Pipeline | Local |
| SIT | If approved | Pipeline | Local |
| Prod | Never | Pipeline only | Never |
