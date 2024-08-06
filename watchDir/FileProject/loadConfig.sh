#!/bin/bash

# Function to decrypt values
decrypt() {
    echo "$1" | openssl enc -aes-256-cbc -d -a -pbkdf2 -pass pass:"$SECRET_KEY"
}

# Secret key for decryption (must be the same as used for encryption)
SECRET_KEY=""

# Load configuration variables
while IFS='=' read -r key value; do
    # Skip comments and empty lines
    [[ "$key" =~ ^#.*$ ]] && continue
    [[ -z "$key" ]] && continue

    # Strip quotes from the value if present
    value=$(echo "$value" | sed 's/^"//;s/"$//')

    # Check if the variable ends with _ENC
    if [[ "$key" == *_ENC ]]; then
        # Get the base variable name without the _ENC suffix
        base_var="${key%_ENC}"
        # Decrypt the value
        decrypted_value=$(decrypt "$value")
        # Export the decrypted variable
        export "$base_var"="$decrypted_value"
    else
        # Export the non-encrypted variable
        export "$key"="$value"
    fi
done < <(cat ./config.env; echo)

# Example usage of decrypted variables
echo "FTP User: $FTP_USER"
echo "FTP Password: $FTP_PASSWORD"
echo "JIRA Token: $JIRA_AUTH_TOKEN"

echo "toto: $JXRAY_USER"
echo "tutu: $DIR_TO_WATCH"