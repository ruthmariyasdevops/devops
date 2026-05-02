# DevOps Scripts

A collection of production-tested Bash, PowerShell, and Python scripts for deployment validation, monitoring config migration, log analysis, and operational tasks.

## Scripts

### Bash (`/bash`)

| Script | Description |
|--------|-------------|
| `deployment-validator.sh` | Validates deployment health — checks pod readiness, crash loops, and endpoint availability |
| `log-tail-multi.sh` | Tail logs from multiple OpenShift pods simultaneously |
| `cleanup-old-images.sh` | Removes Docker images older than N days from a registry |

### PowerShell (`/powershell`)

| Script | Description |
|--------|-------------|
| `azure-apim-backup.ps1` | Exports Azure API Management configuration to JSON |
| `keyvault-secret-rotate.ps1` | Rotates Key Vault secrets and updates App Service config |
| `pipeline-trigger.ps1` | Triggers an Azure DevOps pipeline via REST API |

### Python (`/python`)

| Script | Description |
|--------|-------------|
| `newrelic-config-migrate.py` | Migrates New Relic alert policies and dashboards across environments |
| `sonarqube-report.py` | Pulls SonarQube project metrics and generates a summary report |

## Usage

Each script includes usage instructions in the header comments. Example:

```bash
# Validate a deployment
./bash/deployment-validator.sh my-app my-namespace

# Rotate a Key Vault secret
./powershell/keyvault-secret-rotate.ps1 -VaultName kv-myapp-prod -SecretName db-password

```

## Tech Stack

![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat&logo=gnu-bash&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat&logo=powershell&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)
