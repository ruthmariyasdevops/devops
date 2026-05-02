# Azure Bicep Infrastructure

Modular Azure infrastructure-as-code using Bicep — deploy App Services, Key Vault, API Management, and networking in under 10 minutes.

## Structure

```
.
├── modules/
│   ├── appservice/     # App Service Plan + Web App
│   ├── keyvault/       # Key Vault with RBAC policies
│   ├── apim/           # API Management instance + APIs
│   └── networking/     # VNet, Subnets, NSGs
├── environments/
│   ├── dev/            # Dev environment parameters
│   ├── staging/        # Staging environment parameters
│   └── prod/           # Production environment parameters
└── main.bicep          # Root template — orchestrates all modules
```

## Quick Deploy

```bash
# Login to Azure
az login
az account set --subscription "<your-subscription-id>"

# Create resource group
az group create --name rg-myapp-dev --location eastus

# Deploy full stack to dev
az deployment group create \
  --resource-group rg-myapp-dev \
  --template-file main.bicep \
  --parameters @environments/dev/parameters.json
```

## What Gets Deployed

- **App Service** (Linux, P1v3 plan) with managed identity
- **Key Vault** with RBAC — App Service identity granted Secret Reader
- **API Management** (Developer tier) with health probe and rate limiting policy
- **Virtual Network** with App Service VNet integration subnet

## Tech Stack

![Azure](https://img.shields.io/badge/Azure-0078D4?style=flat&logo=microsoft-azure&logoColor=white)
![Bicep](https://img.shields.io/badge/Bicep-0078D4?style=flat&logo=microsoft-azure&logoColor=white)
