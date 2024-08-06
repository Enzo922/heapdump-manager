#! /bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

if [ "$#" -ne 1 ]; then
        echo "Usage: $0 <Ticket name>"
        exit 1
fi

FILE_NAME=$(basename "${NEW_FILE}")

#File name without ticket name and ticket number if mentioned
INFOS=$(echo $NEW_FILE | sed 's/^[^_]*_//')
log "infos= $INFOS"

#Extract the server name in the infos
SERVERNAME=$(echo $INFOS | sed 's/^\([^0-9]*[0-9]*\).*/\1/')
log "server name=$SERVERNAME"

#File name without the server name
RESULT=$(echo $INFOS | sed "s/^${SERVERNAME}-//")
log "File name without server name= $RESULT"

#Extract the environment name and the date in the infos
ENVIRONMENTNAME=$(echo $RESULT | sed 's/\(.*\)-[0-9].*/\1/')
log "environment name: $ENVIRONMENTNAME"

DATE=$(echo $RESULT | sed 's/.*-\([0-9][0-9]*\).*/\1/')
log "date: $DATE"

year=$(echo $DATE | cut -c1-4)
month=$(echo $DATE | cut -c5-6)
day=$(echo $DATE | cut -c7-8)
hour=$(echo $DATE | cut -c9-10)
minute=$(echo $DATE | cut -c11-12)
second=$(echo $DATE | cut -c13-14)

PARSEDATE="$day/$month/$year at ${hour}h${minute} ${second}s"
log "cleaner date: $PARSEDATE"

#txt file where the title and the description are written
TIT="${DIR_TO_PROJECT}/ticket_title.txt"
DESC="${DIR_TO_PROJECT}/ticket_description.txt"

#Check if we find a server name and an environment name
if [ -z "$SERVERNAME" ] && [ -z "$ENVIRONMENTNAME" ]; then
	TITLE=$(cat "$TIT")
	log "$TITLE"
	DESCRIPTION=$(sed -e "s/{ENVIRONMENT_NAME}//g" -e "s/{SERVER_NAME}//g" "$DESC")
else
	TITLE=$(sed -e "s/{ENVIRONMENT_NAME}/$ENVIRONMENTNAME/g" -e "s/{SERVER_NAME}/$SERVERNAME/g" "$TIT")
	log "$TITLE"
	DESCRIPTION=$(sed -e "s/{ENVIRONMENT_NAME}/$ENVIRONMENTNAME/g" -e "s/{SERVER_NAME}/$SERVERNAME/g" "$DESC")
	log "$DESCRIPTION"
fi

#Check if we find a date
if [ -z "$DATE" ]; then
	DESCRIPTION=$(echo "$DESCRIPTION" | sed "s/at date {DATE}//g")
	log "$DESCRIPTION"
else
	DESCRIPTION=$(echo "$DESCRIPTION" | sed "s|{DATE}|$PARSEDATE|g")
	log "$DESCRIPTION"
fi

#Remove the carriage return and line break to make the description correct for the cURL

PROJECT_KEY=$1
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

# Remplacer les retours à la ligne par \n
curl -X POST -H "Authorization: Bearer $JIRA_AUTH_TOKEN" \
     -H "Content-Type: application/json" \
     -d "$json_data" "$JIRA_URL"
