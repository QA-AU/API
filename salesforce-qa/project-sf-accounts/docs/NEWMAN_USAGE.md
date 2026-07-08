# Newman Usage - salesforce-qa/project-sf-accounts

## Install

```bash
npm install -g newman
```

## Run

```bash
newman run collections/feature-sample/project-sf-accounts-sample-api.collection.json \
  -e ~/.postman/environments/salesforce-qa-project-sf-accounts-qa.postman_environment.json
```

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
