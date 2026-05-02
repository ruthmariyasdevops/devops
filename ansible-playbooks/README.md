# Ansible Playbooks

Ansible playbooks and roles for automated application deployment, configuration management, and monitoring agent setup across dev, staging, and production environments.

## Structure

```
.
├── site.yml                    # Master playbook
├── deploy-app.yml              # Application deployment playbook
├── configure-monitoring.yml    # Monitoring agent setup (Datadog / New Relic)
├── roles/
│   ├── common/                 # Base OS configuration
│   ├── app-deploy/             # Application deployment role
│   └── monitoring-agent/       # Monitoring agent installation role
├── inventory/
│   ├── dev                     # Dev hosts
│   ├── staging                 # Staging hosts
│   └── prod                    # Production hosts
└── group_vars/
    ├── all.yml                 # Variables for all environments
    ├── dev.yml                 # Dev-specific variables
    └── prod.yml                # Production variables
```

## Usage

```bash
# Run full site deployment
ansible-playbook site.yml -i inventory/dev

# Deploy application only
ansible-playbook deploy-app.yml -i inventory/staging --extra-vars "app_version=1.2.3"

# Install monitoring agents
ansible-playbook configure-monitoring.yml -i inventory/prod

# Dry run (check mode)
ansible-playbook deploy-app.yml -i inventory/dev --check --diff
```

## Tech Stack

![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=flat&logo=ansible&logoColor=white)
![Azure](https://img.shields.io/badge/Azure-0078D4?style=flat&logo=microsoft-azure&logoColor=white)
![Datadog](https://img.shields.io/badge/Datadog-632CA6?style=flat&logo=datadog&logoColor=white)
