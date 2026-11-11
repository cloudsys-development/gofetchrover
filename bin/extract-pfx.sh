#!/bin/bash
# Setup script for GoFetchRover
# Version 2025.06.21

echo "------------------------"
echo "PFX Extraction Script"
echo "------------------------"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export GOFETCHROVER="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ "$#" -ne 2 ]]; then
  echo "Usage: $0 <pfx-filename> <pfx-password>" >&2
  echo "The PFX file must be in $GOFETCHROVER/volumes/secrets." >&2
  exit 2
fi

PFX_NAME="$1"
PFX_PASSWORD="$2"

echo ""
echo ""
echo " Directory listing for: $GOFETCHROVER/volumes/secrets/"
ls -la "$GOFETCHROVER/volumes/secrets/"
echo ""
echo ""

# Set default directory
DEFAULT_PFX_DIR="$GOFETCHROVER/volumes/secrets"

echo "client_key.pem, client_certificate.pem and root_certificate.pem will be saved to $GOFETCHROVER/volumes/secrets"
echo ""

filename=""

# Append to full path
PFX_FILE="$DEFAULT_PFX_DIR/$PFX_NAME"

# Check if file exists
if [ ! -f "$PFX_FILE" ]; then
  echo "File not found: $PFX_FILE"
  exit 1
fi

# Extract the private key (unencrypted with -nodes)
echo "Extracting private key to client_key.pem..."
if ! PFX_PASSWORD="$PFX_PASSWORD" openssl pkcs12 -in "$PFX_FILE" -nocerts -nodes -passin env:PFX_PASSWORD -out "$GOFETCHROVER/volumes/secrets/client_key$filename.pem"; then
  echo "Failed to extract the private key." >&2
  exit 1
fi

# Extract the client certificate
echo "Extracting client certificate to client_certificate.pem..."
if ! PFX_PASSWORD="$PFX_PASSWORD" openssl pkcs12 -in "$PFX_FILE" -clcerts -nokeys -passin env:PFX_PASSWORD -out "$GOFETCHROVER/volumes/secrets/client_certificate$filename.pem"; then
  echo "Failed to extract the client certificate." >&2
  exit 1
fi

# Extract the root/CA certificate(s)
echo "Extracting CA certificate(s) to root_certificate.pem..."
if ! PFX_PASSWORD="$PFX_PASSWORD" openssl pkcs12 -in "$PFX_FILE" -cacerts -nokeys -passin env:PFX_PASSWORD -out "$GOFETCHROVER/volumes/secrets/root_certificate$filename.pem"; then
  echo "Failed to extract the CA certificate(s)." >&2
  exit 1
fi

echo ""
echo "Extraction complete. Files saved in:"
echo " - $GOFETCHROVER/volumes/secrets/client_key$filename.pem"
echo " - $GOFETCHROVER/volumes/secrets/client_certificate$filename.pem"
echo " - $GOFETCHROVER/volumes/secrets/root_certificate$filename.pem"
echo ""