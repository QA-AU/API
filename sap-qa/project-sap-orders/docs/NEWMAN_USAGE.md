# Newman Usage - sap-qa/project-sap-orders

## Install

```bash
npm install -g newman
```

## Run

```bash
newman run collections/feature-sample/project-sap-orders-sample-api.collection.json \
  -e ~/.postman/environments/sap-qa-project-sap-orders-qa.postman_environment.json
```

## CI/CD

Pipeline runs only changed .collection.json files on PR.
Results saved to test-results/<env>/.
