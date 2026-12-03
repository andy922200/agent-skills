# shellcheck shell=bash
#
# Copy installation (--copy).
#
# Uses: SCRIPT_DIR
# Sourced by install.sh; defines functions only.

# ------------------------------------------------------------
# Copy one skill into a target directory.
#
# Existing real directories are project-owned and preserved. An
# existing expected installer symlink is replaced so --copy can
# migrate an earlier symlink installation to a real directory.
# ------------------------------------------------------------
copy_skill() {
  local skill="$1"
  local target_dir="$2"
  local expected_link="$3"
  local label="$4"
  local source="${SCRIPT_DIR}/${skill}"
  local target="${target_dir}/${skill}"
  local replace_installer_link=false
  local staging_dir

  if [[ -L "$target" ]]; then
    local current_target
    current_target="$(readlink "$target")"

    if [[ "$current_target" == "$expected_link" ]]; then
      replace_installer_link=true
    else
      echo "Conflict: $label/$skill is already a symlink to:"
      echo "  $current_target"
      echo "Expected installer link:"
      echo "  $expected_link"
      echo
      echo "Skipping this skill."
      return 1
    fi
  elif [[ -e "$target" ]]; then
    echo "Preserved: $label/$skill"
    echo "  Existing project-specific skill was not overwritten."
    return 1
  fi

  # Copy to a sibling temporary directory first. This keeps an existing
  # installer symlink intact if the copy itself fails.
  if ! staging_dir="$(mktemp -d "${target_dir}/.${skill}.copy.XXXXXX")"; then
    echo "Error: Could not create a temporary directory for $label/$skill." >&2
    return 1
  fi

  # -L makes the installed skill a complete copy even if a future skill
  # contains symlinked files or directories.
  if ! cp -RL "$source" "${staging_dir}/${skill}"; then
    echo "Error: Could not copy $label/$skill." >&2
    rm -rf "$staging_dir"
    return 1
  fi

  if [[ "$replace_installer_link" == true ]]; then
    # Check again before removing it in case another process changed it
    # while this skill was being staged.
    if [[ ! -L "$target" || "$(readlink "$target")" != "$expected_link" ]]; then
      echo "Conflict: $label/$skill changed while preparing the copy."
      rm -rf "$staging_dir"
      return 1
    fi

    if ! rm "$target"; then
      echo "Error: Could not replace the installer symlink at $label/$skill." >&2
      rm -rf "$staging_dir"
      return 1
    fi
  elif [[ -e "$target" || -L "$target" ]]; then
    echo "Conflict: $label/$skill was created while preparing the copy."
    rm -rf "$staging_dir"
    return 1
  fi

  if ! mv "${staging_dir}/${skill}" "$target"; then
    echo "Error: Could not install the copied skill at $label/$skill." >&2
    rm -rf "$staging_dir"
    return 1
  fi

  rmdir "$staging_dir" || true

  if [[ "$replace_installer_link" == true ]]; then
    echo "Copied: $label/$skill (replaced installer symlink)"
  else
    echo "Copied: $label/$skill"
  fi
}
