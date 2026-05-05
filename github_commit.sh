#!/bin/bash
# ============================================================================
#  Script to commit the AndroidSOSApp project.
#  This script will reset any existing local git repository and FORCE PUSH.
# ============================================================================

set -e # Exit immediately if a command exits with a non-zero status.

echo "IMPORTANT: This script will REMOVE any existing .git directories in this"
echo "folder to start a clean synchronization. It will then FORCE PUSH"
echo "to the remote repository 'AndroidSOSApp', overwriting its history."
echo ""
echo "It will attempt to create the repository as PUBLIC if it doesn't exist."
echo ""
read -p "Press Enter to continue..."

# Change to the project directory
SCRIPT_DIR="$(dirname "$0")"
cd "$SCRIPT_DIR" || { echo "ERROR: Could not change to the script directory."; exit 1; }

echo "--- Cleaning up old Git directories for a fresh start..."
if [ -d ".git" ]; then
    echo "Removing main .git directory..."
    rm -rf ".git"
fi

echo "--- Creating .gitignore file (Android Optimized)..."
cat << EOF > .gitignore
# Gradle files
.gradle/
build/
app/build/

# IDE files
.idea/
*.iml
*.ipr
*.iws
.project
.classpath
.settings/

# Local configuration (SENSITIVE: Contains local SDK paths)
local.properties

# Log files
*.log

# Android Studio / Captures
captures/
.externalNativeBuild/

# OS specific
.DS_Store
Thumbs.db

# Virtual environments (if any)
.venv/
venv/
EOF

echo "--- Initializing fresh Git repository..."
git init || { echo "ERROR: 'git init' failed. Is Git installed and in your PATH?"; exit 1; }

echo "--- Checking/Creating remote public repository..."
REPO_NAME="AndroidSOSApp"
# Note: I am assuming the username 'Loppera' based on your template. 
# If it is different, the script will adjust based on gh auth status.
GH_USER=$(gh api user -q .login)
if ! gh repo view "$GH_USER/$REPO_NAME" > /dev/null 2>&1; then
    echo "Repository does not exist. Creating public repository '$REPO_NAME'..."
    gh repo create "$REPO_NAME" --public --confirm || echo "Warning: Failed to create repo (it might already exist or name is different)."
else
    echo "Repository '$REPO_NAME' exists. Ensuring it is public..."
    gh repo edit "$GH_USER/$REPO_NAME" --visibility public || echo "Warning: Could not change visibility."
fi

echo "--- Staging files..."
# Stage all files in the current directory
git add . || { echo "ERROR: 'git add' failed."; exit 1; }

echo "--- Creating the initial commit..."
read -p "Enter commit message (e.g., Initial commit): " commitMessage
if [ -z "$commitMessage" ]; then commitMessage="Initial commit"; fi
git commit -m "$commitMessage" || { echo "ERROR: 'git commit' failed."; exit 1; }

echo "--- Renaming the branch to 'main'..."
git branch -M main || { echo "ERROR: 'git branch -M main' failed."; exit 1; }

echo "--- Setting up remote origin..."
REPO_URL="git@github.com:$GH_USER/$REPO_NAME.git"
if git remote add origin "$REPO_URL"; then
    echo "Remote 'origin' added successfully."
else
    echo "WARNING: 'git remote add origin' failed. The remote might already exist."
    echo "Attempting to set the URL instead."
    git remote set-url origin "$REPO_URL" || \
        { echo "ERROR: Failed to set the remote URL."; exit 1; }
fi

echo "--- Force pushing the commit to GitHub..."
# Using --force to overwrite remote history, resolving conflicts for this initial setup.
git push --force -u origin main || 
    { echo "ERROR: 'git push' failed. Check your credentials and repository permissions."; exit 1; }

echo "---"
echo "--- Successfully pushed to $GH_USER/$REPO_NAME (Public)!"
echo "---"
read -p "Press Enter to finish..."
