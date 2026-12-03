# shellcheck shell=bash
#
# Interactive skill selection.
#
# Calls: list_skills, is_installed (catalog.sh)
# Sets:  selected
# Sourced by install.sh; defines functions only.

# ------------------------------------------------------------
# Interactive multi-select menu.
#
# Stores the chosen skills in $selected as a comma-separated
# list. Written for Bash 3.2, the version shipped with macOS.
# ------------------------------------------------------------
select_skills_menu() {
  local names=() installed=() checked=()
  local skill count=0 cursor=0 drawn=false
  local i key rest pointer circle box all_checked

  while IFS= read -r skill; do
    [[ -n "$skill" ]] || continue

    names[count]="$skill"
    checked[count]=false

    if is_installed "$skill"; then
      installed[count]=true
    else
      installed[count]=false
    fi

    count=$((count + 1))
  done < <(list_skills)

  if [[ $count -eq 0 ]]; then
    echo "No shared skills found."
    exit 0
  fi

  echo "Select skills to install  (● installed, ○ not installed)"
  echo "↑/↓ move, space select, a all, enter confirm, q quit"
  echo

  # Hide the text cursor, and always restore it on the way out.
  trap 'printf "\033[?25h"' EXIT
  trap 'exit 130' INT TERM
  printf '\033[?25l'

  while true; do
    if [[ "$drawn" == true ]]; then
      printf '\033[%dA' "$count"
    fi
    drawn=true

    for ((i = 0; i < count; i++)); do
      pointer=" "
      circle="○"
      box="[ ]"
      [[ $i -eq $cursor ]] && pointer=">"
      [[ "${installed[i]}" == true ]] && circle="●"
      [[ "${checked[i]}" == true ]] && box="[x]"

      printf '\033[2K%s %s %s %s\n' "$pointer" "$box" "$circle" "${names[i]}"
    done

    # IFS= keeps space from being stripped to an empty string,
    # which would make it indistinguishable from Enter.
    IFS= read -rsn1 key || key="q"

    # Arrow keys arrive as three bytes: ESC [ A.
    if [[ "$key" == $'\033' ]]; then
      IFS= read -rsn2 rest || rest=""
      key="${key}${rest}"
    fi

    case "$key" in
      $'\033[A'|$'\033OA'|k)
        cursor=$(((cursor + count - 1) % count))
        ;;

      $'\033[B'|$'\033OB'|j)
        cursor=$(((cursor + 1) % count))
        ;;

      " ")
        if [[ "${checked[cursor]}" == true ]]; then
          checked[cursor]=false
        else
          checked[cursor]=true
        fi
        ;;

      a)
        # Select everything, or clear if everything is selected.
        all_checked=true
        for ((i = 0; i < count; i++)); do
          [[ "${checked[i]}" == true ]] || all_checked=false
        done

        for ((i = 0; i < count; i++)); do
          if [[ "$all_checked" == true ]]; then
            checked[i]=false
          else
            checked[i]=true
          fi
        done
        ;;

      "")
        break
        ;;

      q)
        echo
        echo "Cancelled."
        exit 0
        ;;
    esac
  done

  printf '\033[?25h'
  trap - EXIT INT TERM
  echo

  selected=""
  for ((i = 0; i < count; i++)); do
    if [[ "${checked[i]}" == true ]]; then
      selected="${selected:+${selected},}${names[i]}"
    fi
  done

  if [[ -z "$selected" ]]; then
    echo "No skills selected."
    exit 0
  fi
}
