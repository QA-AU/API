module.exports = {
  reporters: ['cli', 'json'],
  reporter: {
    json: {
      export: './test-results/output.json'
    }
  },
  timeout: {
    request: 30000,
    script: 10000
  },
  insecure: false,
  bail: false,
  color: 'auto'
};
