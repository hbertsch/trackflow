#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
KEYS_DIR="$ROOT_DIR/googlePlaySigningKeys"
KEYSTORE_FILE="$KEYS_DIR/upload-keystore.jks"
KEY_PROPERTIES="$KEYS_DIR/key.properties"

# Create keys directory if it doesn't exist
mkdir -p "$KEYS_DIR"

# Check if keystore already exists
if [ -f "$KEYSTORE_FILE" ] && [ -f "$KEY_PROPERTIES" ]; then
  echo "✅ Signing keys already exist in $KEYS_DIR"
  exit 0
fi

echo "🔑 Setting up Google Play signing keys..."
echo ""

# Prompt for passwords
echo "You will need to provide:"
echo "  - Store password (for the keystore)"
echo "  - Key password (for the signing key)"
echo "  - Your name and organization details"
echo ""
read -p "Press Enter to continue..."
echo ""

# Generate keystore
keytool -genkey -v \
  -keystore "$KEYSTORE_FILE" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload

# After keytool finishes, ask for passwords to store in properties
echo ""
echo "Now we need to save your passwords to key.properties"
read -sp "Enter the store password you just created: " STORE_PASSWORD
echo ""
read -sp "Enter the key password you just created: " KEY_PASSWORD
echo ""

# Create key.properties file
cat > "$KEY_PROPERTIES" << EOF
storePassword=$STORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=upload
storeFile=$KEYSTORE_FILE
EOF

# Secure the files
chmod 600 "$KEYSTORE_FILE"
chmod 600 "$KEY_PROPERTIES"

echo ""
echo "✅ Signing keys created successfully!"
echo ""
echo "📁 Keystore: $KEYSTORE_FILE"
echo "📁 Properties: $KEY_PROPERTIES"
echo ""
echo "⚠️  IMPORTANT: Back up these files securely!"
echo "⚠️  Add googlePlaySigningKeys/ to .gitignore to prevent committing secrets"
