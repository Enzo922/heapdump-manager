#!/bin/bash
source ./loadConfig.sh
source "$DIR_TO_PROJECT/common.sh"


# Extract the file name without the gz extension
DZIP="${1%.*}"
log "décompresser le fichier : $1"

# Unzip the file and save it in the /tmp directory
HPROF_PATH="/tmp/$DZIP"
HPROF_BASENAME="$(basename "${HPROF_PATH}")"
log "HPROF_BASENAME: $HPROF_BASENAME"
cd /tmp
gunzip -c "$1" > $HPROF_BASENAME  
log "Fichier décompressé enregistré sous : $HPROF_BASENAME"

# Create a HTML file with jxray
log `whoami`
sudo chown $JXRAY_USER $HPROF_BASENAME
echo "Hello" 1>&2
#sudo -u $JXRAY_USER echo -e "\n1703-dfde-3fa1-360" | sudo -u $JXRAY_USER /opt/jxray-2-8-6/jxray.sh $HPROF_BASENAME 1>&2
sudo -u $JXRAY_USER echo -e "\n" | sudo -u $JXRAY_USER /opt/jxray-2-8-6/jxray.sh $HPROF_BASENAME 1>&2
HPROF_HTML="${HPROF_BASENAME%.hprof}.html"
log "Fichier HTML créé avec le contenu : $HPROF_HTML"


echo /tmp/"$HPROF_HTML"

