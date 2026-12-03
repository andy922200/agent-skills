# shellcheck shell=bash
#
# Prepare the target project and install one skill.
#
# Sets:  install_failed, when a link or copy operation fails
# Uses:  PROJECT_DIR, SCRIPT_DIR, AGENTS_SKILLS_SOURCE_DIR,
#        AGENTS_SKILLS_DIR, CLAUDE_SKILLS_DIR, install_type
# Calls: link_agents_skill, link_claude_skill (link.sh),
#        copy_skill (copy.sh)
# Sourced by install.sh; defines functions only.

# ------------------------------------------------------------
# Ensure .agents/skills and .claude/skills are real directories.
#
# We intentionally do NOT allow either directory itself to be
# a symlink, because both locations may contain project-specific
# skills.
# ------------------------------------------------------------
prepare_directories() {
  local dir

  for dir in "$AGENTS_SKILLS_DIR" "$CLAUDE_SKILLS_DIR"; do
    if [[ -L "$dir" ]]; then
      echo "Error: ${dir#"$PROJECT_DIR"/} is currently a symlink." >&2
      echo "It must be a real directory so project-specific skills can coexist." >&2
      exit 1
    fi

    if [[ -e "$dir" && ! -d "$dir" ]]; then
      echo "Error: ${dir#"$PROJECT_DIR"/} exists but is not a directory." >&2
      exit 1
    fi

    mkdir -p "$dir"
  done
}

# ------------------------------------------------------------
# Install one shared skill.
# ------------------------------------------------------------
# install_type is set, and install_failed is read, by install.sh.
# shellcheck disable=SC2154,SC2034
install_skill() {
  local skill="$1"
  local source="${SCRIPT_DIR}/${skill}"

  if [[ ! -d "$source" || ! -f "$source/SKILL.md" ]]; then
    echo "Skill not found: $skill" >&2
    return 1
  fi

  # The link and copy functions return:
  #   0  installed or already in place
  #   1  skipped, existing content preserved
  #   2  failed
  local status=0

  if [[ "$install_type" == "copy" ]]; then
    # Keep one canonical copy. Claude must continue to resolve the same
    # files through .agents/skills so edits cannot diverge between tools.
    copy_skill "$skill" "$AGENTS_SKILLS_DIR" "${AGENTS_SKILLS_SOURCE_DIR}/${skill}" ".agents/skills" || status=$?
  else
    # Install into .agents first.
    #
    # If .agents already contains a project-specific skill with
    # the same name, do not create a Claude link pointing to it
    # while pretending it is the shared skill.
    link_agents_skill "$skill" || status=$?

    if [[ $status -eq 1 ]]; then
      echo "Skipped Claude link for: $skill"
      return 0
    fi
  fi

  # A failed .agents install must not leave a Claude link behind.
  if [[ $status -eq 2 ]]; then
    install_failed=true
    echo "Skipped Claude link for: $skill"
    return 0
  fi

  link_claude_skill "$skill" || status=$?

  if [[ $status -eq 2 ]]; then
    install_failed=true
  fi
}
