#!/bin/bash

# Help function
show_help() {
    echo "Usage: $0 <string_to_encrypt> <secret_key>"
    echo
    echo "Arguments:"
    echo "  string_to_encrypt  The string to encrypt"
    echo "  secret_key         The secret key for encryption"
    exit 1
}

# Check the number of arguments
if [ "$#" -ne 2 ]; then
    echo "Error: Incorrect number of arguments."
    show_help
fi

# Get the arguments
STRING_TO_ENCRYPT="$1"
SECRET_KEY="$2"

# Check that arguments are not empty
if [ -z "$STRING_TO_ENCRYPT" ] || [ -z "$SECRET_KEY" ]; then
    echo "Error: Arguments must not be empty."
    show_help
fi

# Encrypt the string
ENCRYPTED_STRING=$(echo -n "$STRING_TO_ENCRYPT" | openssl enc -aes-256-cbc -a -salt -pbkdf2 -pass pass:"$SECRET_KEY")

# Display the encrypted string
echo "$ENCRYPTED_STRING"
