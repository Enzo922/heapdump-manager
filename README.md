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
- Checks the file's name and extracts the project name, the number (if given), and the matching name in TPM

### createTicket.sh
- 1 argument: JIRA project name
- Creates the JIRA project with the name in argument and recovers the server name, environment name, and date from the file name to create the title and description

### addFile.sh
- 2 arguments:
    - Project key
    - HTML File generated with JXRay
- Adds the HTML File to the JIRA ticket

### cpFile.sh
- 4 arguments:
    - File which comes in the directory
    - Project name
    - FTP name
    - Ticket number
- Connects to the customer's FTP server and adds the file to the folder matching the JIRA ticket

### common.sh
- No arguments
- Allows viewing of logs (found in /tmp/watchDir.log)

### getPassword.sh
- Not currently used (using a generic user for FTP server access)
- Retrieves the password for the user needed to connect
- 1 supposed argument: username of the project