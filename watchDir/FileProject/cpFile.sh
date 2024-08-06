#! /bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

# $1 = File
# $2 = project name
# $3 = ftp name
# $4 = ticket number
log "Arguments: $1 $2 $3 $4" 

#if [ $# -ne 3] && [ ! -f $1]; then
#    echo "Usage $0 <file> <project name> <XXX>" | logger -t watchDir.service
#    exit 1
#fi

FILE=$1
PROJECT_NAME=$2
FTP_NAME=$3
NUMBER=$4

# Convert ftp name in majuscules
#MAJ_FTP_NAME=$(echo "$FTP_NAME" | tr '[:lower:]' '[:upper:]')

# Combine ftp name with number
COMBINED_VAR="${PROJECT_NAME}-${NUMBER}"
log "combined var: $COMBINED_VAR"

#getPassword.sh: get the password of the ftp server with the ftp name
#pswd=$("${DIR_TO_PROJECT}/getPassword.sh" $FTP_NAME)
log "connection..." 
#log "$FTP_NAME $pswd"
#Connexion to ftp server
#lftp -u $FTP_NAME,$pswd ftp.jahia.com << EOF

lftp -u $FTP_USER,$FTP_PASSWORD ftp.jahia.com << EOF
cd $FTP_NAME

#Creation of Directory
mkdir $COMBINED_VAR
cd $COMBINED_VAR

#Insert the file
put "$FILE" 
EOF
