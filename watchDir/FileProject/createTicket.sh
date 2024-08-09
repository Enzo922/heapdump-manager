#! /bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

if [ "$#" -ne 3 ]; then
        echo "Usage: $0 <Ticket name> <TITLE> <DESCRIPTION>"
        exit 1
fi

PROJECT_KEY=$1
TITLE=$2
DESCRIPTION=$3

log "title: $TITLE"
log "description:$DESCRIPTION"


#Remove the carriage return and line break to make the description correct for the cURL

JIRA_URL="https://support.jahia.com/rest/api/2/issue"
ISSUE_TYPE="Task"
CUSTOMFIELD_10071="Production"
CUSTOMFIELD_10020="none"

  json_data=$(jq -n \
    --arg projectKey "$PROJECT_KEY" \
    --arg title "$TITLE" \
    --arg description "$DESCRIPTION" \
    --arg issueType "$ISSUE_TYPE" \
    --arg customfield10071 "$CUSTOMFIELD_10071" \
    --arg customfield10020 "$CUSTOMFIELD_10020" \
    '{
      fields: {
        project: { key: $projectKey },
        summary: $title,
        description: $description,
        issuetype: { name: $issueType },
        customfield_10071: { value: $customfield10071 },
        customfield_10020: $customfield10020
      }
    }'
  )

# Replace back lines by \n
curl -X POST -H "Authorization: Bearer $JIRA_AUTH_TOKEN" \
     -H "Content-Type: application/json" \
     -d "$json_data" "$JIRA_URL"
