#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Shared Agent Skills Installer
# ============================================================
#
# Run this script from the target project's root directory.
# Windows is not supported.
#
# Usage:
#   ../agent-skills/install.sh          (interactive menu)
#   ../agent-skills/install.sh --all
#   ../agent-skills/install.sh --all --copy
#   ../agent-skills/install.sh --skills shadcn-vue,testing
#   ../agent-skills/install.sh --list
#
# Result:
#
#   project/
#   ├── .agents/
#   │   └── skills/
#   │       ├── shadcn-vue
#   │       │   -> /path/to/agent-skills/shadcn-vue
#   │       └── project-specific-skill/
#   │
#   └── .claude/
#       └── skills/
#           ├── shadcn-vue
#           │   -> ../../.agents/skills/shadcn-vue
#           └── claude-project-specific-skill/
#
# Default shared skill flow:
#
#   agent-skills/<skill>
#           ↑
#   .agents/skills/<skill>
#           ↑
#   .claude/skills/<skill>
#
# With --copy, .agents/skills receives a real copy and .claude/skills still
# links to that copy so SKILL.md has one canonical source.
# Existing project-specific skills are preserved.
#
# This file is the entry point; the functions live in scripts/.
# ============================================================

# Windows is not supported: under Git Bash, for example, `ln -s` copies
# files instead of linking them. Stop before anything is touched.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    echo "Error: Windows is not supported." >&2
    echo "Copy the skill folders into your project by hand. See README.md." >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
PROJECT_DIR="$(pwd -P)"

# When the shared-skills repository and target project are siblings, use a
# relative link. It remains valid if their shared parent directory is moved.
PROJECT_PARENT_DIR="$(cd "${PROJECT_DIR}/.." && pwd -P)"
SIBLING_DIR="${PROJECT_PARENT_DIR}/$(basename "$SCRIPT_DIR")"

if [[ -d "$SIBLING_DIR" && "$(cd "$SIBLING_DIR" && pwd -P)" == "$SCRIPT_DIR" ]]; then
  AGENTS_SKILLS_SOURCE_DIR="../../../$(basename "$SCRIPT_DIR")"
else
  AGENTS_SKILLS_SOURCE_DIR="$SCRIPT_DIR"
fi

AGENTS_SKILLS_DIR="${PROJECT_DIR}/.agents/skills"
CLAUDE_SKILLS_DIR="${PROJECT_DIR}/.claude/skills"

usage() {
  cat <<'EOF'
Usage:
  install.sh
  install.sh --all
  install.sh --all --copy
  install.sh --skills shadcn-vue,testing
  install.sh --skills shadcn-vue,testing --copy
  install.sh --list

Without arguments, an interactive menu is shown.
  ● installed in this project, ○ not installed.

Options:
  --all
      Link all available shared skills.

  --skills LIST
      Link selected shared skills.
      Use a comma-separated list.

      Example:
        --skills shadcn-vue,testing

  --copy
      Copy skills into .agents/skills instead of linking them.
      .claude/skills continues to link to .agents/skills.

  --list
      Show available shared skills.

  -h, --help
      Show this help.
EOF
}

# ------------------------------------------------------------
# Load modules. Resolved from this script's location, because the
# working directory is the target project.
# ------------------------------------------------------------
# shellcheck source=scripts/catalog.sh
source "${SCRIPT_DIR}/scripts/catalog.sh"
# shellcheck source=scripts/menu.sh
source "${SCRIPT_DIR}/scripts/menu.sh"
# shellcheck source=scripts/link.sh
source "${SCRIPT_DIR}/scripts/link.sh"
# shellcheck source=scripts/copy.sh
source "${SCRIPT_DIR}/scripts/copy.sh"
# shellcheck source=scripts/installer.sh
source "${SCRIPT_DIR}/scripts/installer.sh"

# ------------------------------------------------------------
# Parse arguments
# ------------------------------------------------------------
mode=""
selected=""
install_type="link"
install_failed=false

set_mode() {
  local requested_mode="$1"

  if [[ -n "$mode" ]]; then
    echo "Error: Use exactly one of --all, --skills, or --list." >&2
    exit 1
  fi

  mode="$requested_mode"
}

# Only a bare invocation from a terminal opens the menu. Pipes and
# CI keep getting the usage text and a non-zero exit status.
if [[ $# -eq 0 && -t 0 && -t 1 ]]; then
  mode="menu"
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      set_mode "all"
      shift
      ;;

    --skills)
      if [[ $# -lt 2 ]]; then
        echo "Error: --skills requires a comma-separated list." >&2
        exit 1
      fi

      set_mode "selected"
      selected="$2"
      shift 2
      ;;

    --list)
      set_mode "list"
      shift
      ;;

    --copy)
      install_type="copy"
      shift
      ;;

    -h|--help)
      usage
      exit 0
      ;;

    *)
      echo "Unknown option: $1" >&2
      echo
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$mode" ]]; then
  usage
  exit 1
fi

if [[ "$mode" == "list" ]]; then
  list_skills
  exit 0
fi

# Choose before preparing directories, so cancelling leaves the
# target project untouched.
if [[ "$mode" == "menu" ]]; then
  select_skills_menu
  mode="selected"
fi

# ------------------------------------------------------------
# Prepare target project.
# ------------------------------------------------------------
prepare_directories

echo "Shared skills repository:"
echo "  $SCRIPT_DIR"
echo
echo "Target project:"
echo "  $PROJECT_DIR"
echo

# ------------------------------------------------------------
# Install skills.
# ------------------------------------------------------------
case "$mode" in
  all)
    found=false

    while IFS= read -r skill; do
      [[ -n "$skill" ]] || continue

      found=true
      install_skill "$skill"
      echo
    done < <(list_skills)

    if [[ "$found" == false ]]; then
      echo "No shared skills found."
      exit 0
    fi
    ;;

  selected)
    IFS=',' read -ra skills <<< "$selected"

    for skill in "${skills[@]}"; do
      # Trim leading whitespace.
      skill="${skill#"${skill%%[![:space:]]*}"}"

      # Trim trailing whitespace.
      skill="${skill%"${skill##*[![:space:]]}"}"

      [[ -n "$skill" ]] || continue

      install_skill "$skill"
      echo
    done
    ;;
esac

if [[ "$install_failed" == true ]]; then
  echo "Failed: some skills could not be installed. See the errors above." >&2
  exit 1
fi

echo "Done."
