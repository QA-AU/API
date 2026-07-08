# Newman Usage - payments-qa/project-refunds

## Install

```bash
npm install -g newman
```

## Run

```bash
newman run collections/feature-sample/project-refunds-sample-api.collection.json \
  -e ~/.postman/environments/payments-qa-project-refunds-qa.postman_environment.json
```

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
