#!/bin/bash

# cursor-commit.sh
# A script that uses cursor-agent to generate commit messages and lets the user choose

set -e

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔍 Checking git repository status...${NC}"

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo -e "${RED}❌ Error: Not a git repository${NC}"
    exit 1
fi

# Check if there are any changes (staged or unstaged)
if git diff --quiet && git diff --cached --quiet; then
    echo -e "${YELLOW}⚠️  No changes to commit${NC}"
    exit 0
fi

# Check if there are staged changes, if not, stage all changes
if git diff --cached --quiet; then
    echo -e "${YELLOW}📦 No staged changes found. Staging all changes...${NC}"
    git add -A
    echo -e "${GREEN}✓ Changes staged${NC}"
fi

echo ""
echo -e "${BLUE}🤖 Generating commit messages with cursor-agent...${NC}"
echo ""

# Generate commit messages using cursor-agent
COMMIT_MESSAGES=$(cursor-agent commit-message 2>/dev/null || {
    echo -e "${RED}❌ Error: cursor-agent is not available or failed${NC}"
    echo -e "${YELLOW}Please make sure cursor-agent is installed and accessible${NC}"
    exit 1
})

# Function to clean up commit message formatting
clean_commit_message() {
    local msg="$1"
    # Remove leading list markers and numbering (1., 2., 3., [1], [2], etc.)
    msg=$(echo "$msg" | sed -E 's/^[0-9]+\.[ \t]*//')
    msg=$(echo "$msg" | sed -E 's/^\[[0-9]+\][ \t]*//')
    # Remove "Option X:" prefix (case insensitive)
    msg=$(echo "$msg" | sed -E 's/^[Oo]ption [0-9]+:[ \t]*//')
    # Remove markdown bold formatting (**text**)
    msg=$(echo "$msg" | sed -E 's/\*\*([^*]+)\*\*/\1/g')
    # Remove markdown code formatting (`text`)
    msg=$(echo "$msg" | sed -E 's/`([^`]+)`/\1/g')
    # Remove parenthetical notes at the end like (conventional commits)
    msg=$(echo "$msg" | sed -E 's/[ \t]*\([^)]+\)[ \t]*$//')
    # Remove surrounding single quotes
    msg=$(echo "$msg" | sed -E "s/^'(.*)'$/\1/")
    # Remove surrounding double quotes
    msg=$(echo "$msg" | sed -E 's/^"(.*)"$/\1/')
    # Trim leading/trailing whitespace (use literal space and tab)
    msg=$(echo "$msg" | sed -E 's/^[ \t]+//;s/[ \t]+$//')
    echo "$msg"
}

# Parse the commit messages and clean them up
# Store them in an array (compatible with bash 3.2+)
MESSAGES=()
while IFS= read -r line; do
    if [ -n "$line" ]; then
        # Skip lines that are just headers, meta-information, or markdown code fences
        if ! echo "$line" | grep -qiE '^(Suggested|Here are|Options|Choose|```|Providing|Since I|Terminal|Based on)'; then
            cleaned=$(clean_commit_message "$line")
            if [ -n "$cleaned" ] && [ ${#MESSAGES[@]} -lt 3 ]; then
                MESSAGES+=("$cleaned")
            fi
        fi
    fi
done < <(echo "$COMMIT_MESSAGES")

# If we got fewer than 3 messages, try to generate more variations
if [ ${#MESSAGES[@]} -eq 0 ]; then
    echo -e "${RED}❌ Error: No commit messages generated${NC}"
    exit 1
elif [ ${#MESSAGES[@]} -eq 1 ]; then
    # Create variations of the single message
    original="${MESSAGES[0]}"
    # Add a conventional commit style variation if not already present
    if ! echo "$original" | grep -qE '^(feat|fix|docs|style|refactor|test|chore):'; then
        # Try to detect the type from the message
        if echo "$original" | grep -qiE '(add|implement|create|introduce)'; then
            MESSAGES+=("feat: ${original,,}")
        elif echo "$original" | grep -qiE '(fix|resolve|correct)'; then
            MESSAGES+=("fix: ${original,,}")
        elif echo "$original" | grep -qiE '(update|modify|change)'; then
            MESSAGES+=("refactor: ${original,,}")
        else
            MESSAGES+=("chore: ${original,,}")
        fi
    fi
    # Add a simple version as third option
    if [ ${#MESSAGES[@]} -lt 3 ]; then
        MESSAGES+=("Update files")
    fi
elif [ ${#MESSAGES[@]} -eq 2 ]; then
    # Add one more generic option
    MESSAGES+=("${MESSAGES[0]}")
fi

# Display the options
echo -e "${GREEN}📝 Generated commit message options:${NC}"
echo ""
for i in "${!MESSAGES[@]}"; do
    num=$((i + 1))
    echo -e "${YELLOW}[$num]${NC} ${MESSAGES[$i]}"
    echo ""
done

# Prompt user to choose
echo -e "${BLUE}Please select a commit message [1-3]:${NC} "
read -r choice

# Validate input
if ! [[ "$choice" =~ ^[1-3]$ ]]; then
    echo -e "${RED}❌ Invalid choice. Please run the script again and select 1, 2, or 3.${NC}"
    exit 1
fi

# Get the selected message (adjust for 0-based array)
selected_index=$((choice - 1))
selected_message="${MESSAGES[$selected_index]}"

echo ""
echo -e "${GREEN}✓ Selected message:${NC} $selected_message"
echo ""

# Ask if user wants to modify the message
echo -e "${BLUE}Do you want to modify this message? [y/N]:${NC} "
read -r modify_choice

if [[ "$modify_choice" =~ ^[Yy]$ ]]; then
    echo ""
    # Create a temporary file with the selected message
    temp_file=$(mktemp /tmp/cursor-commit.XXXXXX)
    echo "$selected_message" > "$temp_file"
    
    echo -e "${YELLOW}Opening vim to modify commit message...${NC}"
    echo -e "${YELLOW}Edit, then save and quit (:wq) when done.${NC}"
    echo ""
    
    # Open vim
    vim "$temp_file"
    
    # Read the edited message
    edited_message=$(cat "$temp_file")
    rm -f "$temp_file"
    
    # If the user cleared the message, keep the original
    if [ -z "$edited_message" ]; then
        echo -e "${YELLOW}⚠️  Empty message, using original${NC}"
        final_message="$selected_message"
    else
        final_message="$edited_message"
        echo ""
        echo -e "${GREEN}✓ Updated message:${NC} $final_message"
    fi
else
    final_message="$selected_message"
fi

echo ""

# Commit with the final message
echo -e "${BLUE}💾 Committing changes...${NC}"
if git commit -m "$final_message"; then
    echo ""
    echo -e "${GREEN}✅ Successfully committed!${NC}"
    echo ""
    git log -1 --oneline
else
    echo -e "${RED}❌ Commit failed${NC}"
    exit 1
fi

