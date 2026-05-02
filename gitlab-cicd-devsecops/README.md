# GitLab CI/CD DevSecOps Pipeline

Production-ready GitLab CI/CD pipeline with integrated DevSecOps practices — SAST, container scanning, and quality gates — built from real-world enterprise delivery experience.

## Pipeline Stages

```
build → sast-scan → container-scan → test → deploy-dev → deploy-staging → deploy-prod
```

| Stage | Tool | Purpose |
|-------|------|---------|
| `build` | Docker | Build application image |
| `sast-scan` | SonarQube | Static code analysis & quality gate |
| `container-scan` | Trivy | Image vulnerability scan |
| `test` | pytest / jest | Unit & integration tests |
| `deploy-dev` | Helm + OpenShift | Deploy to dev namespace |
| `deploy-staging` | Helm + OpenShift | Deploy to staging (auto) |
| `deploy-prod` | Helm + OpenShift | Deploy to prod (manual gate) |

## Files

```
.
├── .gitlab-ci.yml                  # Main pipeline definition
├── templates/
│   ├── sonarqube.gitlab-ci.yml     # SonarQube SAST template
│   ├── trivy-scan.gitlab-ci.yml    # Container scan template
│   └── openshift-deploy.gitlab-ci.yml  # OpenShift Helm deploy template
└── scripts/
    ├── health-check.sh             # Post-deploy health check
    └── notify-slack.sh             # Slack notifications
```

## Variables Required (set in GitLab CI/CD Settings → Variables)

| Variable | Description |
|----------|-------------|
| `SONAR_HOST_URL` | SonarQube server URL |
| `SONAR_TOKEN` | SonarQube authentication token |
| `REGISTRY_URL` | Container registry URL |
| `REGISTRY_USER` | Registry username |
| `REGISTRY_PASSWORD` | Registry password (masked) |
| `OPENSHIFT_SERVER` | OpenShift API server URL |
| `OPENSHIFT_TOKEN` | OpenShift service account token |
| `SLACK_WEBHOOK_URL` | Slack incoming webhook URL |

## Tech Stack

![GitLab CI](https://img.shields.io/badge/GitLab%20CI-FC6D26?style=flat&logo=gitlab&logoColor=white)
![SonarQube](https://img.shields.io/badge/SonarQube-4E9BCD?style=flat&logo=sonarqube&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![OpenShift](https://img.shields.io/badge/OpenShift-EE0000?style=flat&logo=red-hat-open-shift&logoColor=white)
![Helm](https://img.shields.io/badge/Helm-0F1689?style=flat&logo=helm&logoColor=white)
