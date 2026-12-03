# shellcheck shell=bash
#
# Symlink installation.
#
# Uses: AGENTS_SKILLS_SOURCE_DIR, AGENTS_SKILLS_DIR, CLAUDE_SKILLS_DIR
# Sourced by install.sh; defines functions only.

# ------------------------------------------------------------
# Link one skill into .agents/skills
#
# .agents/skills/<skill>
#   -> ../../../agent-skills/<skill> (when the repositories are siblings)
#   -> /absolute/path/to/agent-skills/<skill> (otherwise)
# ------------------------------------------------------------
link_agents_skill() {
  local skill="$1"
  local source="${AGENTS_SKILLS_SOURCE_DIR}/${skill}"
  local target="${AGENTS_SKILLS_DIR}/${skill}"

  if [[ -L "$target" ]]; then
    local current_target
    current_target="$(readlink "$target")"

    if [[ "$current_target" == "$source" ]]; then
      echo "Already linked: .agents/skills/$skill"
      return 0
    fi

    echo "Conflict: .agents/skills/$skill is already a symlink to:"
    echo "  $current_target"
    echo "Expected:"
    echo "  $source"
    echo
    echo "Skipping this skill."
    return 1
  fi

  if [[ -e "$target" ]]; then
    echo "Preserved: .agents/skills/$skill"
    echo "  Existing project-specific skill was not overwritten."
    return 1
  fi

  if ! ln -s "$source" "$target"; then
    echo "Error: Could not link .agents/skills/$skill." >&2
    return 2
  fi

  echo "Linked: .agents/skills/$skill -> $source"
}

# ------------------------------------------------------------
# Link one skill into .claude/skills
#
# .claude/skills/<skill>
#   -> ../../.agents/skills/<skill>
# ------------------------------------------------------------
link_claude_skill() {
  local skill="$1"

  local source="../../.agents/skills/${skill}"
  local target="${CLAUDE_SKILLS_DIR}/${skill}"

  if [[ -L "$target" ]]; then
    local current_target
    current_target="$(readlink "$target")"

    if [[ "$current_target" == "$source" ]]; then
      echo "Already linked: .claude/skills/$skill"
      return 0
    fi

    echo "Conflict: .claude/skills/$skill is already a symlink to:"
    echo "  $current_target"
    echo "Expected:"
    echo "  $source"
    echo
    echo "Preserving existing Claude configuration."
    return 1
  fi

  if [[ -e "$target" ]]; then
    echo "Preserved: .claude/skills/$skill"
    echo "  Existing Claude-specific project skill was not overwritten."
    return 1
  fi

  if ! ln -s "$source" "$target"; then
    echo "Error: Could not link .claude/skills/$skill." >&2
    return 2
  fi

  echo "Linked: .claude/skills/$skill -> $source"
}
