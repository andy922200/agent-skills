# shellcheck shell=bash
#
# Which shared skills exist, and which are already installed.
#
# Uses: SCRIPT_DIR, AGENTS_SKILLS_DIR, CLAUDE_SKILLS_DIR
# Sourced by install.sh; defines functions only.

# ------------------------------------------------------------
# List available shared skills
#
# A valid skill must be a top-level directory in the shared
# repository and contain SKILL.md.
# ------------------------------------------------------------
list_skills() {
  local dir

  for dir in "${SCRIPT_DIR}"/*; do
    [[ -d "$dir" ]] || continue
    [[ -f "$dir/SKILL.md" ]] || continue

    basename "$dir"
  done | sort
}

# ------------------------------------------------------------
# A skill counts as installed when either tool can read its
# SKILL.md in this project. Broken symlinks do not count.
# ------------------------------------------------------------
is_installed() {
  local skill="$1"

  [[ -f "${AGENTS_SKILLS_DIR}/${skill}/SKILL.md" ||
     -f "${CLAUDE_SKILLS_DIR}/${skill}/SKILL.md" ]]
}
