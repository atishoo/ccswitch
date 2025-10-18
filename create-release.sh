#!/bin/bash

# GitHub Release Creation Script
# Usage: ./create-release.sh <github_token>

set -e

# Check if token is provided
if [ -z "$1" ]; then
    echo "❌ GitHub token is required"
    echo "Usage: $0 <github_token>"
    echo ""
    echo "To get a token:"
    echo "1. Go to https://github.com/settings/tokens"
    echo "2. Click 'Generate new token (classic)'"
    echo "3. Select 'repo' scope"
    echo "4. Copy the token"
    echo ""
    exit 1
fi

TOKEN="$1"
REPO="atishoo/cc-switch"
TAG="v1.0.0"
TITLE="CCswitch v1.0.0"

echo "🚀 Creating GitHub Release for $TAG..."

# Create release using GitHub API
RELEASE_DATA=$(cat <<EOF
{
  "tag_name": "$TAG",
  "target_commitish": "main",
  "name": "$TITLE",
  "body": $(cat RELEASE_NOTES_EN.md | jq -Rs .),
  "draft": false,
  "prerelease": false
}
EOF
)

# Create release
echo "📝 Creating release..."
RESPONSE=$(curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/repos/$REPO/releases \
  -d "$RELEASE_DATA")

# Get upload URL
UPLOAD_URL=$(echo "$RESPONSE" | jq -r .upload_url | sed 's/{?name,label}//')

if [ "$UPLOAD_URL" = "null" ]; then
    echo "❌ Failed to create release"
    echo "$RESPONSE" | jq .
    exit 1
fi

echo "✅ Release created successfully!"
echo "📤 Uploading assets..."

# Upload all files from dist/
for file in dist/*; do
    if [ -f "$file" ]; then
        filename=$(basename "$file")
        echo "  📁 Uploading $filename..."

        curl -s -X POST \
          -H "Authorization: token $TOKEN" \
          -H "Content-Type: application/octet-stream" \
          --data-binary @"$file" \
          "$UPLOAD_URL?name=$filename" > /dev/null

        echo "  ✅ $filename uploaded"
    fi
done

echo ""
echo "🎉 Release $TAG created successfully!"
echo "🔗 View at: https://github.com/$REPO/releases/tag/$TAG"