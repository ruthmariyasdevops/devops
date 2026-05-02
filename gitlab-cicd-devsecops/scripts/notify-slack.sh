#!/usr/bin/env bash
# Slack deployment notification
# Usage: ./notify-slack.sh <app> <version> <environment> <status>

set -euo pipefail

APP="${1:?}"
VERSION="${2:?}"
ENVIRONMENT="${3:?}"
STATUS="${4:?}"
WEBHOOK_URL="${SLACK_WEBHOOK_URL:?SLACK_WEBHOOK_URL env var not set}"

if [[ "$STATUS" == "success" ]]; then
  COLOR="#36a64f"
  ICON=":white_check_mark:"
  TEXT="Deployment successful"
else
  COLOR="#cc0000"
  ICON=":x:"
  TEXT="Deployment failed"
fi

PAYLOAD=$(cat <<EOF
{
  "attachments": [
    {
      "color": "$COLOR",
      "blocks": [
        {
          "type": "section",
          "text": {
            "type": "mrkdwn",
            "text": "$ICON *$TEXT*\n*App:* \`$APP\`\n*Version:* \`$VERSION\`\n*Environment:* \`$ENVIRONMENT\`\n*Pipeline:* <$CI_PIPELINE_URL|View Pipeline>"
          }
        }
      ]
    }
  ]
}
EOF
)

curl -s -X POST \
  -H 'Content-type: application/json' \
  --data "$PAYLOAD" \
  "$WEBHOOK_URL"

echo "Slack notification sent."
