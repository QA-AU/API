# Credential Setup - payments-qa/project-refunds

## Quick Start

```bash
git clone https://github.com/QA-AU/API.git
cd API/payments-qa/project-refunds
```

## Setup Environment

```bash
# Copy template for QA
cp environments/qa.env.template.json \
   ~/.postman/environments/payments-qa-project-refunds-qa.postman_environment.json

# Fill in values:
#   "source": "hardcoded" → already filled, no action
#   "source": "vault"     → replace <VAULT:...> with real value
```

## Run Tests

```bash
newman run collections/feature-sample/project-refunds-sample-api.collection.json \
  -e ~/.postman/environments/payments-qa-project-refunds-qa.postman_environment.json
```

## Commit (Collections Only)

```bash
git checkout -b feature/my-new-tests
git add payments-qa/project-refunds/collections/
git commit -m "Add new tests"
git push origin feature/my-new-tests
# Submit PR to Workspace Owner
```

## Rules

- NEVER commit .postman_environment.json files
- NEVER hardcode credentials in collections
- ALWAYS use `{{vault:secret_name}}` for sensitive values
- ALWAYS work on feature branches, submit PRs
