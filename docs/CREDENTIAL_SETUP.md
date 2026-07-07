# Credential Setup Guide

## Prerequisites

- Git installed
- Newman installed (`npm install -g newman`)
- Postman desktop app installed
- AWS IAM credentials (for vault-sourced secrets)

## Setup Steps (Per Project)

### 1. Clone the repo

```bash
git clone https://github.com/QA-AU/API.git
cd API
```

### 2. Identify your project

| Team | Project | Collection Path |
|------|---------|----------------|
| Team 1 | Project A | `collections/team-1/project-a/` |
| Team 1 | Project B | `collections/team-1/project-b/` |
| Team 2 | Project C | `collections/team-2/project-c/` |

### 3. Copy environment template

```bash
# Example: Team 1, Project A, QA environment
cp environments/team-1/project-a/qa.env.template.json \
   ~/.postman/environments/team1-project-a-qa.postman_environment.json
```

### 4. Fill in credential values

Open the copied file and replace placeholder values:

- **`"source": "hardcoded"`** → Value is already filled in, no action needed
- **`"source": "vault"`** → Replace `<VAULT:...>` with actual value:
  - Option A: Request from Secrets Manager
  - Option B: Fetch via AWS CLI: `aws secretsmanager get-secret-value --secret-id <secret-name>`
  - Option C: Link in Postman Vault → AWS Secrets Manager integration

### 5. Run tests locally

```bash
newman run collections/team-1/project-a/project-a-api.collection.json \
  -e ~/.postman/environments/team1-project-a-qa.postman_environment.json
```

### 6. Commit collections only

```bash
git checkout -b feature/my-new-tests
git add collections/
git commit -m "Add new tests for project-a"
git push origin feature/my-new-tests
# Submit PR to Workspace Owner
```

## Important Rules

- **NEVER** commit `.postman_environment.json` files (blocked by .gitignore)
- **NEVER** hardcode credentials in collection JSON files
- **ALWAYS** use `{{vault:secret_name}}` for sensitive values in requests
- **ALWAYS** work on feature branches, submit PRs for review
