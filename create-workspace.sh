#!/bin/bash
# ============================================================
# Workspace Generator
# ============================================================
# Creates a full workspace structure inside the API repo.
#
# Usage:
#   ./create-workspace.sh <domain-subteam> <project-1> [project-2] ...
#
# Examples:
#   ./create-workspace.sh integrations-qa project-alpha project-beta
#   ./create-workspace.sh sap-dev project-sap-hooks
# ============================================================

set -e

if [ $# -lt 2 ]; then
    echo "Usage: ./create-workspace.sh <domain-subteam> <project-1> [project-2] ..."
    echo ""
    echo "Examples:"
    echo "  ./create-workspace.sh integrations-qa project-alpha project-beta"
    echo "  ./create-workspace.sh sap-qa project-sap-orders"
    exit 1
fi

WORKSPACE=$1
shift
PROJECTS=("$@")

if [ ! -f ".gitignore" ]; then
    echo "ERROR: Run this from the API repo root."
    exit 1
fi

if [ -d "$WORKSPACE" ]; then
    echo "WARNING: $WORKSPACE already exists."
    read -p "Overwrite? (y/n): " confirm
    if [ "$confirm" != "y" ]; then exit 1; fi
    rm -rf "$WORKSPACE"
fi

echo ""
echo "Creating workspace: $WORKSPACE"
echo "Projects: ${PROJECTS[*]}"
echo "─────────────────────────────────────"

WS="$WORKSPACE"

# ─── Directories ───
for proj in "${PROJECTS[@]}"; do
    mkdir -p "$WS/$proj/collections/shared"
    mkdir -p "$WS/$proj/environments"
    mkdir -p "$WS/$proj/newman"
    mkdir -p "$WS/$proj/test-results/qa"
    mkdir -p "$WS/$proj/test-results/sit"
    mkdir -p "$WS/$proj/test-results/prod"
    mkdir -p "$WS/$proj/docs"
    mkdir -p "$WS/$proj/.github/workflows"
done

# ─── .gitkeep ───
find "$WS" -name "test-results" -type d -exec sh -c '
    for d in "$1"/qa "$1"/sit "$1"/prod; do
        [ -d "$d" ] && touch "$d/.gitkeep"
    done
' _ {} \;

# ─── Collections per project ───
for proj in "${PROJECTS[@]}"; do

    # Sample feature collection
    mkdir -p "$WS/$proj/collections/feature-sample"
    cat > "$WS/$proj/collections/feature-sample/${proj}-sample-api.collection.json" << COLEOF
{
  "info": {
    "_postman_id": "$(cat /proc/sys/kernel/random/uuid 2>/dev/null || echo "00000000-0000-0000-0000-$(date +%s)")",
    "name": "${WS} - ${proj} - Sample API Tests",
    "description": "Sample API test collection for ${WS}/${proj}.\\n\\nReplace with your actual API test requests.",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Health Check",
      "item": [
        {
          "name": "GET /health",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{base_url}}/health",
              "host": ["{{base_url}}"],
              "path": ["health"]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test('Status code is 200', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Service is healthy', function () {",
                  "    var jsonData = pm.response.json();",
                  "    pm.expect(jsonData.status).to.eql('healthy');",
                  "});"
                ]
              }
            }
          ]
        }
      ]
    },
    {
      "name": "API Tests",
      "item": [
        {
          "name": "GET /api/v1/resource",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{vault:api_key}}"
              }
            ],
            "url": {
              "raw": "{{base_url}}/api/v1/resource",
              "host": ["{{base_url}}"],
              "path": ["api", "v1", "resource"]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test('Status code is 200', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Response has data', function () {",
                  "    var jsonData = pm.response.json();",
                  "    pm.expect(jsonData).to.have.property('data');",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "POST /api/v1/resource",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              },
              {
                "key": "Authorization",
                "value": "Bearer {{vault:api_key}}"
              }
            ],
            "body": {
              "mode": "raw",
              "raw": "{\\n    \\"name\\": \\"Test Item\\",\\n    \\"description\\": \\"Created by ${proj} test suite\\"\\n}"
            },
            "url": {
              "raw": "{{base_url}}/api/v1/resource",
              "host": ["{{base_url}}"],
              "path": ["api", "v1", "resource"]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test('Status code is 201', function () {",
                  "    pm.response.to.have.status(201);",
                  "});",
                  "",
                  "pm.test('Item created', function () {",
                  "    var jsonData = pm.response.json();",
                  "    pm.expect(jsonData).to.have.property('id');",
                  "    pm.environment.set('created_id', jsonData.id);",
                  "});"
                ]
              }
            }
          ]
        }
      ]
    }
  ]
}
COLEOF

    # Shared helpers
    cat > "$WS/$proj/collections/shared/helpers.collection.json" << 'HELPEOF'
{
  "info": {
    "_postman_id": "00000000-shared-0000-0000-000000000000",
    "name": "Shared Helpers",
    "description": "Shared utility requests and test helpers.",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Utilities",
      "item": [
        {
          "name": "GET /health (Generic)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{base_url}}/health",
              "host": ["{{base_url}}"],
              "path": ["health"]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test('Service is reachable', function () {",
                  "    pm.response.to.have.status(200);",
                  "});",
                  "",
                  "pm.test('Response time is acceptable', function () {",
                  "    pm.expect(pm.response.responseTime).to.be.below(5000);",
                  "});"
                ]
              }
            }
          ]
        }
      ]
    }
  ]
}
HELPEOF

    # ─── Environment templates ───
    for env in qa sit prod; do
        if [ "$env" = "prod" ]; then
            BASE_URL="<VAULT:${WS}/${proj}/prod/base-url>"
            BASE_SRC="vault"
        else
            BASE_URL="https://${env}.${proj}.api.example.com"
            BASE_SRC="hardcoded"
        fi

        cat > "$WS/$proj/environments/${env}.env.template.json" << ENVEOF
{
  "name": "${WS}-${proj}-${env}",
  "description": "Environment template for ${WS}/${proj} - ${env} environment",
  "values": [
    {
      "key": "base_url",
      "value": "${BASE_URL}",
      "source": "${BASE_SRC}",
      "enabled": true
    },
    {
      "key": "api_key",
      "value": "<VAULT:${WS}/${proj}/${env}/api-key>",
      "source": "vault",
      "enabled": true
    },
    {
      "key": "test_username",
      "value": "test.user@example.com",
      "source": "hardcoded",
      "enabled": true
    },
    {
      "key": "test_password",
      "value": "<VAULT:${WS}/${proj}/${env}/test-password>",
      "source": "vault",
      "enabled": true
    },
    {
      "key": "environment",
      "value": "${env}",
      "source": "hardcoded",
      "enabled": true
    },
    {
      "key": "timeout_ms",
      "value": "30000",
      "source": "hardcoded",
      "enabled": true
    }
  ]
}
ENVEOF
    done

    # ─── Newman ───
    cat > "$WS/$proj/newman/package.json" << NPMEOF
{
  "name": "${WS}-${proj}-runner",
  "version": "1.0.0",
  "description": "Newman runner for ${WS}/${proj}",
  "scripts": {
    "test:qa": "newman run ../collections/**/*.collection.json --reporters cli,json --reporter-json-export ../test-results/qa/result.json",
    "test:sit": "newman run ../collections/**/*.collection.json --reporters cli,json --reporter-json-export ../test-results/sit/result.json"
  },
  "dependencies": {
    "newman": "^6.0.0",
    "newman-reporter-htmlextra": "^1.23.0"
  }
}
NPMEOF

    cat > "$WS/$proj/newman/newman.config.js" << 'NCEOF'
module.exports = {
  reporters: ['cli', 'json'],
  reporter: { json: { export: './test-results/output.json' } },
  timeout: { request: 30000, script: 10000 },
  insecure: false,
  bail: false,
  color: 'auto'
};
NCEOF

    # ─── CI/CD (feature-level, runs only changed collections) ───
    cat > "$WS/$proj/.github/workflows/newman-ci.yml" << CIEOF
name: Newman - ${WS}/${proj}

on:
  push:
    branches: [main, develop]
    paths:
      - '${WS}/${proj}/collections/**'
  pull_request:
    branches: [main, develop]
    paths:
      - '${WS}/${proj}/collections/**'

jobs:
  test-changed-collections:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Install Newman
        run: npm install -g newman

      - name: Run only changed collections
        env:
          BASE_URL: \${{ secrets.QA_BASE_URL }}
          API_KEY: \${{ secrets.QA_API_KEY }}
        run: |
          CHANGED=\$(git diff --name-only origin/main...HEAD \\
            | grep '${WS}/${proj}/collections/.*\\.collection\\.json\$' || true)

          if [ -z "\$CHANGED" ]; then
            echo "No collection changes in ${WS}/${proj}. Skipping."
            exit 0
          fi

          echo "Changed collections:"
          echo "\$CHANGED"
          echo ""

          FAILED=0
          for COLLECTION in \$CHANGED; do
            echo "========================================="
            echo "Running: \$COLLECTION"
            echo "========================================="
            newman run "\$COLLECTION" \\
              --env-var "base_url=\$BASE_URL" \\
              --env-var "api_key=\$API_KEY" \\
              --env-var "environment=qa" \\
              --reporters cli,json || FAILED=1
          done

          if [ "\$FAILED" -eq 1 ]; then
            echo "One or more collections failed."
            exit 1
          fi

      - name: Commit Results
        if: github.ref == 'refs/heads/main'
        run: |
          git config user.name "postman-ci-bot-${WS}"
          git config user.email "postman-ci-bot-${WS}@org.local"
          git add ${WS}/${proj}/test-results/ || true
          git commit -m "CI: results for ${WS}/${proj} [#\${{ github.run_number }}]" || echo "No changes"
          git push || echo "Results saved as artifact"
CIEOF

    # ─── Docs ───
    cat > "$WS/$proj/docs/CREDENTIAL_SETUP.md" << CSEOF
# Credential Setup - ${WS}/${proj}

## Quick Start

\`\`\`bash
git clone https://github.com/QA-AU/API.git
cd API/${WS}/${proj}
\`\`\`

## Setup Environment

\`\`\`bash
# Copy template for QA
cp environments/qa.env.template.json \\
   ~/.postman/environments/${WS}-${proj}-qa.postman_environment.json

# Fill in values:
#   "source": "hardcoded" → already filled, no action
#   "source": "vault"     → replace <VAULT:...> with real value
\`\`\`

## Run Tests

\`\`\`bash
newman run collections/feature-sample/${proj}-sample-api.collection.json \\
  -e ~/.postman/environments/${WS}-${proj}-qa.postman_environment.json
\`\`\`

## Commit (Collections Only)

\`\`\`bash
git checkout -b feature/my-new-tests
git add ${WS}/${proj}/collections/
git commit -m "Add new tests"
git push origin feature/my-new-tests
# Submit PR to Workspace Owner
\`\`\`

## Rules

- NEVER commit .postman_environment.json files
- NEVER hardcode credentials in collections
- ALWAYS use \`{{vault:secret_name}}\` for sensitive values
- ALWAYS work on feature branches, submit PRs
CSEOF

    cat > "$WS/$proj/docs/ENVIRONMENT_GUIDE.md" << EGEOF
# Environment Guide - ${WS}/${proj}

## Templates

\`\`\`
environments/
├── qa.env.template.json
├── sit.env.template.json
└── prod.env.template.json
\`\`\`

## Variable Sourcing

| Source | Meaning | Action |
|--------|---------|--------|
| hardcoded | Safe value, pre-filled | Copy as-is |
| vault | Sensitive placeholder | Fetch from AWS Secrets Manager |

## Vault Naming: \`${WS}/${proj}/<env>/<key>\`

## Who Runs What

| Env | Contributor | SA | WO |
|-----|-----------|-----|-----|
| QA | Local | Pipeline | Local |
| SIT | If approved | Pipeline | Local |
| Prod | Never | Pipeline only | Never |
EGEOF

    cat > "$WS/$proj/docs/NEWMAN_USAGE.md" << NUEOF
# Newman Usage - ${WS}/${proj}

## Install

\`\`\`bash
npm install -g newman
\`\`\`

## Run

\`\`\`bash
newman run collections/feature-sample/${proj}-sample-api.collection.json \\
  -e ~/.postman/environments/${WS}-${proj}-qa.postman_environment.json
\`\`\`

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
NUEOF

done

# ─── Workspace README ───
cat > "$WS/README.md" << WSEOF
# ${WORKSPACE}

## Projects

$(for proj in "${PROJECTS[@]}"; do echo "- **${proj}**: \`${proj}/\`"; done)

## Structure

Each project contains:
\`\`\`
<project>/
├── collections/       ← Feature collections
│   ├── feature-x/
│   └── shared/
├── environments/      ← Templates (qa, sit, prod)
├── newman/            ← Runner config
├── test-results/      ← CI/CD output
├── docs/              ← Setup guides
└── .github/workflows/ ← CI/CD pipeline
\`\`\`
WSEOF

echo ""
echo "✓ Workspace '$WORKSPACE' created with ${#PROJECTS[@]} project(s)."
echo ""
