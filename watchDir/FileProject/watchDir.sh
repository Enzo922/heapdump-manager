#!/bin/bash
source ./loadConfig.sh
echo "Script started" >> /tmp/watchDir.log
echo "Current user: $(whoami)" >> /tmp/watchDir.log
echo "Arguments: $@" >> /tmp/watchDir.log
echo "Current directory: $(pwd)" >> /tmp/watchDir.log
echo "Param:$1"


#Directory where are the files of the project
export DIR_TO_PROJECT='/etc/systemd/system/watchDir/FileProject'

#Log Scrpit
source "$DIR_TO_PROJECT/common.sh"

export MODE=$1

log "Script Starting..."

# Using inotifywait to watch when a new file comes in the DIR_TO_WATCH
inotifywait -m -e close_write --format '%w%f' "${DIR_TO_WATCH}" | while read NEW_FILE
do
  export NEW_FILE

  #Check if the file is a .hprof.gz extension
  if [[ "$NEW_FILE" == *.hprof.gz ]]; then
    log "The file $NEW_FILE IS a .hprof.gz file"
  else
    log "Usage: <File>.hprof.gz"
    continue
  fi



  #jxray.sh to unzip the file and convert it to a .hprof.html file
  HTML_FILE=$("${DIR_TO_PROJECT}/jxray.sh" "${NEW_FILE}")
  echo "result of jxray.sh: $HTML_FILE"
  
  #verif.sh checks the file's name and extract the project name, number(if given) and the TPM name
  RES=$(source "${DIR_TO_PROJECT}/verif.sh" $(basename "${NEW_FILE}"))

  VERIF_EXITCODE=$?
  log "VERIF_EXITCODE=$VERIF_EXITCODE"


  if [[ "$VERIF_EXITCODE" -gt 1 ]]; then
    #If bad file name, put the HTML FILE in a CLOUD ticket
    log "Non respect of name's format, Usage <NAME>-<NUMBER>_<infos>.hprof"

    TITLE=$(echo $RES | cut -d '|' -f 1)
    DESCRIPTION=$(echo $RES | cut -d '|' -f 2)
    log "title:$TITLE"
    log "description:$DESCRIPTION"

    #Creation Ticket JIRA CLOUD
    JIRA_RESPONSE=$("${DIR_TO_PROJECT}/createTicket.sh" "CLOUD" "${TITLE}" "${DESCRIPTION}")
    log "Infos new ticket: $JIRA_RESPONSE"
    #Cut the request result to only keep the new name of the created ticket
    TICKET_KEY=$(echo "$JIRA_RESPONSE" | jq -r .key)
    log "Name of new TICKET_KEY: $TICKET_KEY"
    #Add the file to the new created ticket
    "${DIR_TO_PROJECT}/addFile.sh" ${TICKET_KEY} "${HTML_FILE}"

    #Add to the ftp server domcloud
    JIRA_NUM=$(echo "$TICKET_KEY" | cut -d - -f 2)
    ("${DIR_TO_PROJECT}/cpFile.sh" "${NEW_FILE}" "domcloud" ${TICKET_KEY})
    log "file transfered"
    
    rm "$HTML_FILE"
    continue
  fi

  log "result of verif.sh: $RES"

  #TITLE for new ticket
  TITLE=$(echo $RES | cut -d '|' -f 1)
  #DESCRIPTION for new ticket
  DESCRIPTION=$(echo $RES | cut -d '|' -f 2)
  #JIRA_NAME: Name in the File
  JIRA_NAME=$(echo $RES | cut -d '|' -f 3)
  #NUMBER: Number in the File (if given)
  NUMBER=$(echo $RES | cut -d '|' -f 4)
  #Name of ftp name(can be different of JIRA name)
  FTP_NAME=$(echo $RES | cut -d '|' -f 5)

  log "Variables of verif.sh: $JIRA_NAME/$NUMBER/$FTP_NAME"

  log "$NEW_FILE"

  
  # If there already is a ticket number
  if [[ "$VERIF_EXITCODE" -ne 1 ]]; then
    #addFile.sh: attch the file in the JIRA project if exists with the good name and number
    ADD=$("${DIR_TO_PROJECT}/addFile.sh" "${JIRA_NAME}-${NUMBER}" "${HTML_FILE}")
    log "ADD=$ADD"
    #Message sent if the ticket don't exist
    #ERRMSG='{"errorMessages":["LE TICKET N'\''EXISTE PAS"],"errors":{}}'
    #log "ERRMSG=$ERRMSG"

    #If the ticket don't exist
    if echo "$ADD" | grep -q -e "error" -e "Error"; then
      log "Case 2: Ticket ${JIRA_NAME}-${NUMBER} does not exist, creation of ticket"
      #createTicket.sh Create the JIRA ticket
      JIRA_RESPONSE=$("${DIR_TO_PROJECT}/createTicket.sh" "$JIRA_NAME" "${TITLE}" "${DESCRIPTION}")
      log "Infos new ticket: $JIRA_RESPONSE"
      #Cut the request result to only keep the new name of the created ticket
      TICKET_KEY=$(echo "$JIRA_RESPONSE" | jq -r .key)
      log "Name of new TICKET_KEY: $TICKET_KEY"
      #Add the file to the new created ticket
      "${DIR_TO_PROJECT}/addFile.sh" ${TICKET_KEY} "${HTML_FILE}"

      #cpFile.sh: Copy the HTML file in the ftp server with the new project name created
      JIRA_NUM=$(echo "$TICKET_KEY" | cut -d - -f 2)
      ("${DIR_TO_PROJECT}/cpFile.sh" "${NEW_FILE}" "$FTP_NAME" ${TICKET_KEY})
      log "file transfered"
    else
      log "Case 1: Ticket ${JIRA_NAME}-${NUMBER} already exist"
      TICKET_KEY="${JIRA_NAME}-${NUMBER}"
      #cpFile.sh: Copy the HTML file in the ftp server
      ("${DIR_TO_PROJECT}/cpFile.sh" "${NEW_FILE}" "$FTP_NAME" ${TICKET_KEY})
      log "file transfered"
    fi

  else
    log "Case 3: No number of ticket mentioned, take the number of the created ticket"
    #Create a ticket and take the number in the ftp server
    JIRA_RESPONSE=$("${DIR_TO_PROJECT}/createTicket.sh" "$JIRA_NAME" "${TITLE}" "${DESCRIPTION}")
    log "Infos new ticket: $JIRA_RESPONSE"
    #Cut the request result to only keep the new name of the created ticket
    TICKET_KEY=$(echo "$JIRA_RESPONSE" | jq -r .key)
    log "Name of new TICKET_KEY: $TICKET_KEY"
    #Add the file to the new created ticket
    "${DIR_TO_PROJECT}/addFile.sh" ${TICKET_KEY} "${HTML_FILE}"

    #cpFile.sh: Copy the HTML file in the ftp server with the new project name created
    #JIRA_NUM=$(echo "$TICKET_KEY" | cut -d - -f 2)
    ("${DIR_TO_PROJECT}/cpFile.sh" "${NEW_FILE}" "$FTP_NAME" ${TICKET_KEY})
    log "file transfered"
  fi

  rm "$HTML_FILE"

done
