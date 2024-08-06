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
        echo "$NOM_PROJET $NUM_PROJET $MATCH_API"
        break
    else
        log "Not found in this line: $NOM_PROJET"
    fi
done < "$FICHIER"

if [ -z "$MATCH_API" ]; then
    exit 4
fi

if [[ "$NUM_PROJET" =~ ^[0-9]+$ ]]; then
    log "There is a number"
else
    log "There is no number mentioned"
    exit 1
fi


