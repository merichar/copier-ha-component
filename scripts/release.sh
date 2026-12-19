#!/usr/bin/env bash
# Release script for copier-ha-component template
# Usage: ./scripts/release.sh <version>

set -e

# Print the highest release tag, reading legacy v-prefixed tags as bare numbers
latest_tag() {
    git tag | sed 's/^v//' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n1
}

LATEST_TAG=$(latest_tag)

if [ $# -ne 1 ]; then
    echo "Usage: $0 <version>"
    echo "Example: $0 1.0.0"
    if [ -z "$LATEST_TAG" ]; then
        echo "Current latest tag: none"
    else
        echo "Current latest tag: $LATEST_TAG"
    fi
    exit 1
fi

VERSION=$1

# Validate semantic versioning format
if ! [[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Error: Version must be in X.Y.Z format (e.g., 1.2.3)"
    exit 1
fi

# Check for uncommitted changes
if ! git diff-index --quiet HEAD --; then
    echo "Error: You have uncommitted changes. Commit or stash them first."
    exit 1
fi

# Check if tag already exists
if git rev-parse -q --verify "refs/tags/$VERSION" >/dev/null || git rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null; then
    echo "Error: Tag $VERSION already exists"
    exit 1
fi

# Pick up commits pushed since the last pull before tagging
git pull --rebase

# Get latest tag and compare versions
LATEST_TAG=$(latest_tag)
LATEST_TAG=${LATEST_TAG:-0.0.0}

# Function to compare semantic versions
version_gt() {
    # Split versions into arrays
    IFS='.' read -ra V1 <<< "$1"
    IFS='.' read -ra V2 <<< "$2"

    # Compare major
    if [ "${V1[0]}" -gt "${V2[0]}" ]; then return 0; fi
    if [ "${V1[0]}" -lt "${V2[0]}" ]; then return 1; fi

    # Compare minor
    if [ "${V1[1]}" -gt "${V2[1]}" ]; then return 0; fi
    if [ "${V1[1]}" -lt "${V2[1]}" ]; then return 1; fi

    # Compare patch
    if [ "${V1[2]}" -gt "${V2[2]}" ]; then return 0; fi

    return 1
}

if ! version_gt "$VERSION" "$LATEST_TAG"; then
    echo "Error: New version ($VERSION) must be greater than latest tag ($LATEST_TAG)"
    echo "Latest tag: $LATEST_TAG"
    echo "Provided:   $VERSION"
    exit 1
fi

echo "Releasing template $VERSION (previous: $LATEST_TAG)"
echo ""

# Create annotated tag
git tag -a "$VERSION" -m "Release template $VERSION"

echo "Tagged $VERSION"
echo ""
echo "Push with:"
echo "  git push --atomic origin main $VERSION"
echo ""
read -p "Push now? (y/n) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    git push --atomic origin main "$VERSION"
    echo "Released template $VERSION"
else
    echo "Push cancelled. Run manually when ready:"
    echo "  git push --atomic origin main $VERSION"
fi
