#!/bin/bash
# Setup GitHub labels for Ghostty M2 parallel development
# Usage: ./scripts/setup_github_labels.sh

set -e

# Checks
if ! command -v gh &> /dev/null; then
    echo "Error: gh (GitHub CLI) is not installed."
    exit 1
fi

if [[ ! -f ".github/labels-parallel.yml" ]]; then
    echo "Error: .github/labels-parallel.yml not found."
    exit 1
fi

echo "Creating/Updating Ghostty M2 labels..."

# Define labels array (name, color, description)
# Note: In a real environment, we'd use yq, but here we'll define them 
# to ensure it works without extra dependencies.

declare -a labels=(
    "team/alpha:0E8A16:Team Alpha (Infra & Build)"
    "team/beta:1D76DB:Team Beta (Core Zig Pruning)"
    "team/gamma:5319E7:Team Gamma (Frontend & Integration)"
    "wave/1:BFDADC:Wave 1"
    "wave/2:C5DEF5:Wave 2"
    "wave/3:F9D0C4:Wave 3 (optional)"
    "type/delete:D93F0B:Hard Delete / removal work"
    "type/quarantine:FBCA04:Quarantine entry/exit work"
    "type/interface:0052CC:Frozen surface / interface change"
    "type/build:0E8A16:Build system changes"
    "type/ci:0E8A16:CI changes"
    "type/frontend:5319E7:macOS SwiftUI / integration"
    "type/docs:D4C5F9:Documentation only"
    "risk/high:B60205:High-risk change (needs extra scrutiny)"
    "risk/medium:FBCA04:Medium-risk change"
    "risk/low:0E8A16:Low-risk change"
    "gate-fix:006B75:Fixing verify.sh / CI gate failures"
    "hotfix:E99695:Exception: may target main with approval"
)

for label_info in "${labels[@]}"; do
    IFS=":" read -r name color desc <<< "$label_info"
    echo "Processing label: $name"
    gh label create "$name" --color "$color" --description "$desc" --force || true
done

echo "Labels setup complete!"
