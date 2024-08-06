#!/bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

# Check if there is 2 arguments
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <ticket_key> <file_path>"
    exit 1
fi

# Variables
TICKET_KEY=$1
FILE_PATH=$2
JIRA_URL="https://support.jahia.com/rest/api/2/issue/$TICKET_KEY/attachments"

# Check if file exist
if [ ! -f "$FILE_PATH" ]; then
    echo "Error: File $FILE_PATH does not exist."
    exit 1
fi

# Add the file to the ticket
log "JIRA"
curl -X POST \
-H "Authorization: Bearer $JIRA_AUTH_TOKEN" \
-H "X-Atlassian-Token: no-check" \
-F "file=@$FILE_PATH" \
"$JIRA_URL"

log "ID:$1 FILE_PATH:$2 Jira URL: $JIRA_URL"
