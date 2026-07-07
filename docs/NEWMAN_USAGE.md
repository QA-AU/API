# Newman Usage Guide

## Install

```bash
npm install -g newman newman-reporter-htmlextra
```

## Run Tests

### Using environment file
```bash
newman run collections/team-1/project-a/project-a-api.collection.json \
  -e ~/.postman/environments/team1-project-a-qa.postman_environment.json
```

### Using env-var flags (CI/CD style)
```bash
newman run collections/team-1/project-a/project-a-api.collection.json \
  --env-var "base_url=https://qa.api.example.com" \
  --env-var "api_key=$API_KEY"
```

### Using npm scripts
```bash
cd newman
npm install
npm run test:team1-a:qa
```

## Output

Results are saved to `test-results/<team>/<project>/<env>/`.
CI/CD bot commits results automatically on main branch pushes.
