#!/bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"


# Keep only the Project name in the file name
NOM_PROJET=$(echo $1 | cut -d '_' -f 1 | cut -d '-' -f 1)
log "$NOM_PROJET"

# Keep only the Project number in the file name (if exist)
NUM_PROJET=$(echo $1 | cut -d '_' -f 1 | cut -d '-' -f 2)
log "$NUM_PROJET"


if [[ "$NOM_PROJET" =~ ^[A-Z]+$ ]]; then
    log "Correct name"
else
    log "Bad format project name"
    exit 2
fi

# Matching file beetween name in JIRA and ftp
FICHIER="${DIR_TO_PROJECT}/matching.txt"

#Check if file exists
if [ ! -f "$FICHIER" ]; then
    log "The file $FICHIER does not exist."
    exit 3
fi


#File name without ticket name and ticket number if mentioned
INFOS=$(echo $NEW_FILE | sed 's/^[^_]*_//' | sed 's/.hprof.gz//')
log "infos= $INFOS"

#Extract the server name in the infos
SERVERNAME=$(echo $INFOS | sed 's/^\([^0-9]*[0-9]*\).*/\1/')
log "server name=$SERVERNAME"

#File name without the server name
RESULT=$(echo $INFOS | sed "s/^${SERVERNAME}[-_]*//")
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
if { [ -z "$SERVERNAME" ] || [ -z "$ENVIRONMENTNAME" ]; } || [ "$SERVERNAME" = "$ENVIRONMENTNAME" ]; then
	TITLE=$(sed -e "s/{ENVIRONMENT_NAME}/UNKNOWN/g" -e "s/{SERVER_NAME}/UNKNOWN/g" "$TIT")
	log "$TITLE"
	CURRENT_DATE=$(date +"%d/%m/%Y at %Hh%Mmn%Ss")
	DESCRIPTION=$(sed -e "s/{ENVIRONMENT_NAME}/UNKNOWN/g" -e "s/{SERVER_NAME}/UNKNOWN/g" -e "s|{DATE}|$CURRENT_DATE|g" "$DESC")
	log "$DESCRIPTION"
	log "Informations insuffisantes, creation du ticket dans CLOUD"
	echo "$TITLE|$DESCRIPTION"
	exit 4
fi
l
#Check if we find a date
if [ -z "$DATE" ] || [[ ! "$DATE" =~ ^[0-9]+$ ]]; then
	TITLE=$(sed -e "s/{ENVIRONMENT_NAME}/UNKNOWN/g" -e "s/{SERVER_NAME}/UNKNOWN/g" "$TIT")
	log "$TITLE"
	CURRENT_DATE=$(date +"%d/%m/%Y at %Hh%Mmn%Ss")
	DESCRIPTION=$(sed -e "s/{ENVIRONMENT_NAME}/UNKNOWN/g" -e "s/{SERVER_NAME}/UNKNOWN/g" -e "s|{DATE}|$CURRENT_DATE|g" "$DESC")
	log "$DESCRIPTION"
	log "Informations insuffisantes, creation du ticket dans CLOUD"
	exit 4
fi

TITLE=$(sed -e "s/{ENVIRONMENT_NAME}/$ENVIRONMENTNAME/g" -e "s/{SERVER_NAME}/$SERVERNAME/g" "$TIT")
log "$TITLE"
DESCRIPTION=$(sed -e "s/{ENVIRONMENT_NAME}/$ENVIRONMENTNAME/g" -e "s/{SERVER_NAME}/$SERVERNAME/g" -e "s|{DATE}|$PARSEDATE|g" "$DESC")
log "$DESCRIPTION"

# Read the file by line
while IFS= read -r line || [ -n "$line" ]; do
    log "Traitment of line : $line"
    
    # Extract the 2 names
    JIRA_NAME=$(echo "$line" | awk '{print $1}')
    FTP_NAME=$(echo "$line" | awk '{print $2}' | tr -d '\r')
    
    # Check the matching
    if [ "$NOM_PROJET" == "$JIRA_NAME" ]; then
        MATCH_API="$FTP_NAME"
        log "Name of matching project: $MATCH_API"
        echo "$TITLE|$DESCRIPTION|$NOM_PROJET|$NUM_PROJET|$MATCH_API"
        break
    else
        log "Not found in this line: $NOM_PROJET"
    fi
done < "$FICHIER"

if [ -z "$MATCH_API" ]; then
    exit 5
fi

if [[ "$NUM_PROJET" =~ ^[0-9]+$ ]]; then
    log "There is a number"
else
    log "There is no number mentioned"
    exit 1
fi


