# Azure DevOps Pipeline Templates

Reusable Azure DevOps YAML pipeline templates for CI/CD workflows with integrated DevSecOps practices.

## What's Inside

| Template | Description |
|----------|-------------|
| `templates/build-dotnet.yml` | Build & test .NET applications |
| `templates/build-nodejs.yml` | Build & test Node.js applications |
| `templates/sonarqube-scan.yml` | SonarQube SAST integration |
| `templates/docker-build-push.yml` | Build & push Docker image to registry |
| `templates/deploy-azure-appservice.yml` | Deploy to Azure App Service |
| `templates/deploy-openshift.yml` | Deploy to OpenShift via Helm |
| `pipelines/dotnet-full-pipeline.yml` | End-to-end pipeline for .NET apps |
| `pipelines/nodejs-full-pipeline.yml` | End-to-end pipeline for Node.js apps |

## Features

- Multi-stage pipelines (Build → Scan → Test → Deploy)
- SonarQube quality gate enforcement
- Docker image build and push to Azure Container Registry
- Environment-based approvals (Dev → Staging → Prod)
- Azure Key Vault secret integration — no hardcoded credentials
- Slack notifications on success/failure
- Parameterised for easy reuse across projects

## Prerequisites

- Azure DevOps organisation and project
- SonarQube server (self-hosted or SonarCloud)
- Azure Container Registry
- Azure Key Vault with required secrets

## Usage

Reference these templates from your project pipeline:

```yaml
# azure-pipelines.yml in your application repo
resources:
  repositories:
    - repository: templates
      type: github
      name: ruthmariyas/azure-devops-pipeline-templates
      ref: refs/heads/main

stages:
  - template: pipelines/dotnet-full-pipeline.yml@templates
    parameters:
      appName: 'my-app'
      environment: 'production'
      sonarProjectKey: 'my-app-key'
```

## Tech Stack

![Azure DevOps](https://img.shields.io/badge/Azure%20DevOps-0078D7?style=flat&logo=azure-devops&logoColor=white)
![SonarQube](https://img.shields.io/badge/SonarQube-4E9BCD?style=flat&logo=sonarqube&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Azure](https://img.shields.io/badge/Azure-0078D4?style=flat&logo=microsoft-azure&logoColor=white)
