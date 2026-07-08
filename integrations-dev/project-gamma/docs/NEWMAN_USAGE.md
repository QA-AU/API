# Newman Usage - integrations-dev/project-gamma

## Install

```bash
npm install -g newman
```

## Run

```bash
newman run collections/feature-sample/project-gamma-sample-api.collection.json \
  -e ~/.postman/environments/integrations-dev-project-gamma-qa.postman_environment.json
```

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
