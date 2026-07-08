# Newman Usage - integrations-qa/project-beta

## Install

```bash
npm install -g newman
```

## Run

```bash
newman run collections/feature-sample/project-beta-sample-api.collection.json \
  -e ~/.postman/environments/integrations-qa-project-beta-qa.postman_environment.json
```

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
