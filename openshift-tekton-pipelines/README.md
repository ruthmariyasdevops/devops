# OpenShift Tekton Pipelines

Reusable Tekton Task and Pipeline definitions for containerised application delivery on OpenShift. Built from production pipeline patterns with reusable components to reduce new pipeline creation time.

## Structure

```
.
├── tasks/
│   ├── git-clone.yaml          # Clone source repository
│   ├── maven-build.yaml        # Build Java/Maven projects
│   ├── sonarqube-scan.yaml     # SonarQube SAST analysis
│   ├── buildah-build-push.yaml # Build & push OCI image with Buildah
│   ├── helm-deploy.yaml        # Deploy via Helm to OpenShift
│   └── slack-notify.yaml       # Slack pipeline notifications
└── pipelines/
    └── java-app-pipeline.yaml  # End-to-end Java app pipeline
└── triggers/
    └── github-trigger.yaml     # GitHub webhook trigger setup
```

## Quick Start

```bash
# Apply all tasks
oc apply -f tasks/ -n your-namespace

# Apply pipeline
oc apply -f pipelines/java-app-pipeline.yaml -n your-namespace

# Run pipeline manually
tkn pipeline start java-app-pipeline \
  --param GIT_URL=https://github.com/your-org/your-app.git \
  --param GIT_REVISION=main \
  --param IMAGE_NAME=image-registry.openshift-image-registry.svc:5000/your-namespace/your-app \
  --workspace name=source,claimName=pipeline-pvc \
  --showlog
```

## Tech Stack

![OpenShift](https://img.shields.io/badge/OpenShift-EE0000?style=flat&logo=red-hat-open-shift&logoColor=white)
![Tekton](https://img.shields.io/badge/Tekton-FD495C?style=flat&logo=tekton&logoColor=white)
![Helm](https://img.shields.io/badge/Helm-0F1689?style=flat&logo=helm&logoColor=white)
![SonarQube](https://img.shields.io/badge/SonarQube-4E9BCD?style=flat&logo=sonarqube&logoColor=white)
