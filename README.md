# Project Overview

This project automates daily tasks for engineers and the support team, saving time. It performs the following actions:
- Takes a compressed hprof file
- Analyzes it with jxray and generates an HTML file
- Attaches the HTML file to a Jira ticket
- Puts the compressed file on the FTP server for conservation

These actions are executed automatically, allowing you to access the HTML file directly in Jira.

## Instructions to Launch the Service

To launch the service on your machine, run the following commands:

```bash
sudo systemctl daemon-reload
sudo systemctl enable watchDir.service
sudo systemctl start watchDir.service
```

If you modify any of the scripts, execute the commands again but replace the last command with:

```bash
sudo systemctl restart watchDir.service
```

## Command to captur heap dump

Copy an existing hprof file and create or update ticket

```bash
read -p "Enter the Jira project key or Jira ticket key: " PROJECT_KEY && read -p "Enter the path to the existing heap dump file: " heap_dump_file && if [[ -f "$heap_dump_file" ]]; then creation_date=$(stat -c %Y "$heap_dump_file" | date +%Y%m%d%H%M%S -d @$(stat -c %Y "$heap_dump_file")); f=/tmp/${PROJECT_KEY}_dump_"$(echo ${_ROLE}_${HOSTNAME} | cut -d. -f1)-${creation_date}.hprof"; cp "$heap_dump_file" "$f"; gzip "$f"; sftp sftpuser@3.210.19.55:files <<< "put ${f}.gz"; echo "Fichier ${f}.gz successfully sent."; else echo "File $heap_dump_file does not exist"; fi
```

Generate heap dump and create or update Ticket

```bash
read -p "Enter the Jira project key or Jira ticket key: " PROJECT_KEY && f=/tmp/${PROJECT_KEY}_dump_"$(echo ${_ROLE}_${HOSTNAME} | cut -d. -f1)-$(date +%Y%m%d%H%M%S).hprof" && /usr/java/latest/bin/jcmd $(pgrep -u tomcat java) GC.heap_dump $f && gzip $f && sftp sftpuser@3.210.19.55:files <<< "put ${f}.gz"
```

Those command can be easily copied from this site:

https://license.jahia.com/home/useful-shell-commands.html

Link toward sftp password:

https://it.jahia.com/index.php/pwd/view/2298


## Required Packages

This script uses several packages that need to be installed. Here are the descriptions and installation instructions:

### inotifywait

A tool that watches a specified directory, detects new files, and executes scripts with these files.

```bash
sudo yum install inotify-tools
```

### jq

A tool for filtering, slicing, transforming, and grouping JSON data with ease, similar to sed, awk, and grep.

```bash
sudo yum install jq
```

## Presentation of the scripts

### watchDir.sh
- No arguments
- Main script where all the scripts execute

### jxray.sh
- 1 argument: File which comes in the directory
- Unzips the file and converts it to a .hprof.html file

### verif.sh
- 1 argument: File which comes in the directory
- Checks the file's name and extracts the project name, the number (if given), the informations of the file (server name, environment name and date) and the matching name in TPM

### createTicket.sh
- 3 argument: JIRA
    - Project name
    - Ticket title
    - Ticket description
- Creates the JIRA project with the name in argument with the title and the description

### addFile.sh
- 2 arguments:
    - Project key
    - HTML File generated with JXRay
- Adds the HTML File to the JIRA ticket

### cpFile.sh
- 3 arguments:
    - File which comes in the directory
    - FTP name
    - Ticket key (<PROJECT-NAME>-<PROJECT-NUMBER>)
- Connects to the customer's FTP server and adds the file to the folder ticket key

### common.sh
- No arguments
- Allows viewing of logs (found in /tmp/watchDir.log)

### getPassword.sh
- Not currently used (using a generic user for FTP server access)
- Retrieves the password for the user needed to connect
- 1 supposed argument: username of the project
