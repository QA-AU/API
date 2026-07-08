# integrations-qa

## Projects

- **project-alpha**: `project-alpha/`
- **project-beta**: `project-beta/`

## Structure

Each project contains:
```
<project>/
├── collections/       ← Feature collections
│   ├── feature-x/
│   └── shared/
├── environments/      ← Templates (qa, sit, prod)
├── newman/            ← Runner config
├── test-results/      ← CI/CD output
├── docs/              ← Setup guides
└── .github/workflows/ ← CI/CD pipeline
```
