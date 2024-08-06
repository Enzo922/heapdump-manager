#!/bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

# Check if argument (username) is given
if [ -z "$1" ]; then
  log "Usage: $0 <username>"
  exit 1
fi

# User name in argument
USERNAME=$1
log "getPassword.sh Username=$USERNAME"

# Authentification Informations
TPM_URL=https://it.jahia.com/index.php/api/v5/passwords


log $TPM_USER
log $TPM_URL
log $TPM_PASSWORD

# Path toward jq
JQ_PATH="jq"

log $USERNAME
urlencode() {
    "$JQ_PATH" -nr --arg v "$USERNAME" '$v|@uri'
}

# Encoding l'username
log "Encoding username : $USERNAME"
encoded_string=$(urlencode "$USERNAME")
log "Username encoded : $encoded_string"

# API Request to get ID for the specific user 
log "Envoi de la requête pour obtenir l'ID"
ITRESPONSE=$(curl -s -u $TPM_USER:"$TPM_PASSWORD" -H "Content-Type: application/json; charset=utf-8" "$TPM_URL/search/$USERNAME.json") 
log "getPassword.sh: $ITRESPONSE"
# API Request to get id for the specific user 
ID=$(curl -s -u $TPM_USER:"$TPM_PASSWORD" -H "Content-Type: application/json; charset=utf-8" "$TPM_URL/search/$USERNAME.json" | jq -r ".[] | select(.username == \"$USERNAME\") | .id")

log "Résult of request : $ID"


# Check if an ID has been found
if [ -z "$ID" ]; then
    log "No id found for username: $USERNAME"
    exit 1
else
    log "ID for $USERNAME : $ID"
fi

# API Request to get password with the ID 
log "Sending of request to get the password"
PASSWORD=$(curl -s -u $TPM_USER:"$TPM_PASSWORD" -H "Content-Type: application/json; charset=utf-8" "$TPM_URL/$ID.json" | "$JQ_PATH" -r ".password")

# Check if a password has been found
if [ -z "$PASSWORD" ]; then
    log "No password found for username: $USERNAME"
else
    echo $PASSWORD
    log "Password for $USERNAME : $PASSWORD"
fi
