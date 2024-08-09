#! /bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"

# $1 = File
# $2 = project name
# $3 = ftp name
# $4 = ticket number
log "Arguments: $1 $2 $3" 

#if [ $# -ne 3] && [ ! -f $1]; then
#    echo "Usage $0 <file> <project name> <XXX>" | logger -t watchDir.service
#    exit 1
#fi

FILE=$1
FTP_NAME=$2
TICKET_KEY=$3

# Convert ftp name in majuscules
#MAJ_FTP_NAME=$(echo "$FTP_NAME" | tr '[:lower:]' '[:upper:]')


#getPassword.sh: get the password of the ftp server with the ftp name
#pswd=$("${DIR_TO_PROJECT}/getPassword.sh" $FTP_NAME)
log "connection..." 
#log "$FTP_NAME $pswd"
#Connexion to ftp server
#lftp -u $FTP_NAME,$pswd ftp.jahia.com << EOF

lftp -u $FTP_USER,$FTP_PASSWORD ftp.jahia.com << EOF
cd $FTP_NAME

#Creation of Directory
mkdir $TICKET_KEY
cd $TICKET_KEY

#Insert the file
put "$FILE" 
EOF
