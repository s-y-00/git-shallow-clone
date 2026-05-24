#!/bin/bash
# Shallow clone a git repository to a temporary directory
# Usage: ./git-shallow.sh <repo_url> [branch_or_tag]
# Returns: Path to the cloned repository

repo_url="$1"
ref="${2:-HEAD}"

# Extract repository name from URL
if [[ "$repo_url" =~ :// ]]; then
    temp="${repo_url#*://}"
    repo_path="${temp#*/}"
elif [[ "$repo_url" =~ : ]]; then
    repo_path="${repo_url#*:}"
else
    repo_path="$repo_url"
fi
repo_path="${repo_path%.git}"
repo_name="${repo_path##*/}"

# Create temporary directory (prefer workspace tmp/ if writeable, fallback to system temp)
if mkdir -p tmp 2>/dev/null; then
    tmp_dir="tmp"
else
    tmp_dir=$(mktemp -d)
fi

echo "Cloning $repo_url (shallow, ref: $ref) to $tmp_dir/$repo_name..." >&2

# Perform shallow clone
if [ "$ref" = "HEAD" ]; then
    git clone --depth 1 "$repo_url" "$tmp_dir/$repo_name" 2>&1 | grep -v "^Cloning into"
else
    git clone --depth 1 --branch "$ref" "$repo_url" "$tmp_dir/$repo_name" 2>&1 | grep -v "^Cloning into"
fi

if [ -d "$tmp_dir/$repo_name/.git" ]; then
    echo "$tmp_dir/$repo_name"
else
    echo "Error: Failed to clone repository" >&2
    exit 1
fi
