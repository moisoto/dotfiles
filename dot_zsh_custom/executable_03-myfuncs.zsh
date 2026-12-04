function pubip()
{
  local ipv4 ipv6

  ipv4=$(curl -4 -s --connect-timeout 2 "ifconfig.me")
  if [[ -z "$ipv4" ]]; then
    echo "Failed to retrieve public IPv4 address."
  else
    echo "IPv4: $ipv4"
  fi

  ipv6=$(curl -6 -s --connect-timeout 2 "ifconfig.me")
  if [[ -z "$ipv6" || "$ipv6" == "$ipv4" ]]; then
    echo "Failed to retrieve public IPv6 address."
  else
    echo "IPv6: $ipv6"
  fi
}

# xcat: Prettify XML files
function xcat()
{
  if [[ "$1" == "--help" ]]; then
    echo "xcat:  Prettify XML files."
    echo "Usage: xcat filename"
    return 0
  fi

  if [[ -z "$1" ]]; then
    echo "Error: No file specified. Use --help for usage."
    return 1
  fi

  # Check if bat is installed
  if command -v bat >/dev/null 2>&1; then
    xmllint --format "$1" | bat
  else
    xmllint --format "$1"
  fi
}

# mtac: Reverse of cat with a healthy dose of more
function mtac()
{
  if [[ "$1" == "--help" ]]; then
    echo "mtac:  Show a file in reverse line order, page by page."
    echo "Usage: mtac filename"
    return 0
  fi

  if [[ -z "$1" ]]; then
    echo "Error: No file specified. Use --help for usage."
    return 1
  fi

  tail -r "$1" | more
}

ghurl() {
    # Get remote URL and check if it's GitHub
    local remote_url
    remote_url=$(git remote get-url origin 2>/dev/null)

    if [[ $remote_url != *"github.com"* ]]; then
        echo "✖ Not a GitHub repository" >&2
        return 1
    fi

    # Extract owner/repo
    local repo
    repo=$(echo "$remote_url" | sed -E 's#.*github.com[:/]([^/]+/[^/.]+)(\.git)?$#\1#')

    # Determine SHA length
    local sha
    if [[ "$1" == "-l" || "$1" == "--long" ]]; then
        sha=$(git rev-parse HEAD)           # Full SHA
        local mode="full"
    else
        sha=$(git rev-parse --short=8 HEAD) # Short SHA (default)
        local mode="short"
    fi

    local url="https://github.com/${repo}/commit/${sha}"

    # Output
    echo "Github Last Commit URL (using ${mode} SHA):"
    echo "$url\n"

    # Copy to clipboard (macOS)
    echo -n "$url" | pbcopy
    echo "Also Copied to clipboard!\n"
}

function vf()
{
  if [[ "$PWD" == "$HOME" ]] ; then
    echo "Running vf on the home directory is disabled"
    return 0
  fi

  local fzf_opts=(
    --preview "bat --style=numbers --color=always --line-range=:500 {}"
    --color='bg:#4B4B4B,bg+:#3F3F3F,info:#BDBB72,border:#6B6B6B,spinner:#98BC99'
    --color='hl:#719872,fg:#D9D9D9,header:#719872,fg+:#D9D9D9'
    --color='pointer:#E12672,marker:#E17899,prompt:#98BEDE,hl+:#98BC99'
    --style=full
    --height=~100%
  )

  local ftl=$(fzf "${fzf_opts[@]}")
  if [[ -n "$ftl" ]] ; then
    echo "Running vim $ftl"
    vim "$ftl"
  else
    echo "No file was selected"
  fi
}

function td()
{

  if [[ -f ~/.todo/config ]]; then
    source ~/.todo/config
  elif [[ -f ~/.todo.cfg ]]; then
    source ~/.todo.cfg
  fi

  if (( $# < 1 )) || [[ $1 == --help || $1 == -h ]]; then
    printf "Usage: \033[38;5;117mtd <list> <todo.sh command> [args...]\033[0m\n\n"
    printf "Examples:\n"
    printf "\033[38;5;117m  td movies add \"Watch GoT\" \033[38;5;114m# Add new task to list movies.\033[0m\n"
    printf "\033[38;5;117m  td movies ls              \033[38;5;114m# Show items from list movies.\033[0m\n"
    printf "\033[38;5;117m  td movies do 2            \033[38;5;114m# Mark item #2 from list movies as done.\033[0m\n\n"
    printf "\033[38;5;117m  td chores add \"Buy milk\"  \033[38;5;114m# Add new task to list chores.\033[0m\n"
    printf "\033[38;5;117m  td chores list            \033[38;5;114m# Show items from list chores.\033[0m\n"
    printf "\033[38;5;117m  td chores                 \033[38;5;114m# Will also show items from list chores.\033[0m\n"
    printf "\033[38;5;117m  td chores edit            \033[38;5;114m# Will edit chores list file.\033[0m\n\n"
    printf "\033[38;5;117m  td edit                   \033[38;5;114m# Will edit the default todo-txt list.\033[0m\n\n"
    printf "For more info use:\n"
    printf "\033[38;5;117m  todo.sh -h\033[0m\n"
    return 1
  fi

  local todocmd
  local list=$1
  shift

  if [[ "$list" == "edit" ]]; then
    "${EDITOR:-vi}" "$TODO_FILE"
  elif [[ "$1" == "edit" ]]; then
    "${EDITOR:-vi}" "$TODO_DIR/$list.txt"
  elif [[ -f "$TODO_DIR/$list.txt" ]]; then
    todocmd="$@"
    TODO_LIST=$list todo.sh $todocmd 2>/dev/null || echo "Unrecognized todo-txt command \"$todocmd\"."
  else
    todocmd=("$list" "$@") # Include $list in todo-txt command
    todo.sh "${todocmd[@]}" 2>/dev/null ||
    {
      echo "Unrecognized todo-txt command \"$todocmd\"."
      echo "If you want to work with \"$list.txt\" please first create it with:"
      echo "  td $list.txt edit"
      echo
    }
  fi
}

function muxi()
{
  if ! command -v gum &> /dev/null; then
    printf "\033[38;2;255;85;85m✖ The gum utility is required to run this script.\033[0m\n" >&2
    printf "\033[38;2;255;85;85m  For install instructions please visit https://github.com/charmbracelet/gum.\033[0m\n" >&2
    return 1
  fi

  # Check if tmux is installed
  if ! command -v tmux >/dev/null 2>&1; then
    printf "\033[38;2;255;85;85m✖ tmux is not installed.\033[0m\n" >&2
    return 1
  fi

  # Get list of sessions
  local sessions=$(tmux list-sessions -F "#{session_name}" 2>/dev/null)

  # Get list of tmuxinator projects
  local projects=$(tmuxinator list | grep -v "projects:" | tr -s ' ' '\n')

  local selected
  if [[ -n "$1" ]] # A session was specified
  then
    if printf '%s\n' "$sessions" | grep -Fxq "$1"; then
      selected=$1
    else
      if printf '%s\n' ${projects} | grep -Fxq "$1"; then
        echo "Found tmuxinator project $1. Starting it..."
        selected=$1
        tmuxinator start $selected --no-attach
      else
        echo "Session $1 not found!"
        # don't return so the user can pick one from a list
      fi
    fi
  fi

  if [[ -z "$selected" ]]; then
    if [[ -z "$sessions" && -z "$projects" ]]; then
      echo "No tmux sessions found."
      return 0
    fi

    list=$(echo "${sessions}\n${projects}" | sort -u)
    # Let the user pick a session with gum
    selected=$(printf "%s\n" "$list" | gum choose --height 10 --cursor "➤" --header="Choose a Session:" --padding="1 0" --header.foreground="300")

    # If user canceled, exit
    if [ -z "$selected" ]; then
      return 0
    else
      if [[ "$sessions" != *"$selected"* ]]; then
        echo "Starting tmuxinator project $selected..."
        tmuxinator start $selected --no-attach
      fi
    fi

  fi

  echo "Attaching to $selected..."
  # Attach to the selected session
  if [[ "$TERM_PROGRAM" == "iTerm.app" ]]; then
    tmux -CC attach -t "$selected"
  else
    tmux attach -t "$selected"
  fi
}

function md2csv() {
  if [[ -z "$1" ]]; then
    echo "Converts a Markdown table to csv format."
    echo "Usage: md2csv <input.md> [output.csv]" >&2
    echo
    echo "*** For better results use a .md file that only contains a table ***"
    return 1
  fi

  local input="$1"
  local output="$2"

  if [[ ! -f "$input" ]]; then
    echo "File not found: $input" >&2
    return 1
  fi

  # === Clean + properly quoted CSV ===
  local awk_cmd='
    BEGIN { OFS=","; col_count = 0 }
    {
      # Skip separator lines
      if ($0 ~ /^\s*\|?[-:| ]+\|?\s*$/) next

      line = $0

      # trim leading spaces
      gsub(/^\s+/, "", line)

      # Normalize: ensure line starts and ends with |
      # This makes splitting consistent for both styles
      if (line !~ /^\s*\|/) line = "|" line
      if (line !~ /\|\s*$/) line = line "|"

      # Now split by |
      n = split(line, fields, /\|/)

      # On first data row, detect column count
      if (col_count == 0) {
        col_count = n
      }

      # Process each row
      for (i = 2; i < col_count; i++) {
        field = fields[i] ? fields[i] : ""

        # Trim spaces
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", field)

        # Quote if:
        #   - contains comma, quote, space, or newline
        #   - is empty
        #   - starts with 0 followed by digits (preserve leading zeros)
        if (field ~ /[,"\n]/ || field == "" || field ~ /^0[0-9]+$/) {
          gsub(/"/, "\"\"", field)
          field = "\"" field "\""
        }

        printf "%s%s", field, (i < col_count-1 ? OFS : ORS)
      }
    }
  '

  if [[ -n "$output" ]]; then # Output to file
    # Check if output file already exists
    if [[ -f "$output" ]]; then
      echo "Error: Output file already exists: $output" >&2
      echo "Remove it first or choose a different name." >&2
      return 1
    fi

    awk -F'\\|' "$awk_cmd" "$input" > "$output"
    echo "Converted: $input → $output" >&2
  else # Output to terminal
    if [[ -t 1 ]] && command -v bat >/dev/null 2>&1; then
      # [[ -t 1 ]] → checks if file descriptor 1 (stdout) is connected to a terminal.
      # If so, use bat with CSV syntax highlighting
      awk -F'\\|' "$awk_cmd" "$input" | bat --color=always --language=csv
    else
      # Fallback to plain output
      awk -F'\\|' "$awk_cmd" "$input"
    fi
  fi
}

function strip-unicode() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: stripnonascii <file> [encoding]" >&2
        return 1
    fi

    iconv -c -f "${2:-UTF-8}" -t ASCII "$1"
}

function brewserv() {
  local services service pid rv
  services=$(brew services list)

  rv=$?
  (( rv == 0 )) || return $rv

  if [[ -z $services ]]; then
    # No need to give an error since brew will send it to stderr
    return 0
  fi

  printf "\033[38;5;117m=== Brew Services Status ===\033[0m\n"
  printf "$services\n\n"

  echo "$services" | awk 'NR > 1 && $2 == "started" { print $1 }' |
  while read -r service; do
    pid=$(launchctl print "gui/$(id -u)/homebrew.mxcl.$service" 2>/dev/null |
    awk '/pid =/ { print $3; exit }')

    [[ -n $pid ]] || continue

    printf "\033[38;5;117m=== $service ===\033[0m\n"
    ps -o pid,lstart,etime,%cpu,%mem,command -p "$pid"
    echo
  done
}

brewtree() {
    local green_bold=$'\033[1;32m'
    local dim=$'\033[2m'
    local reset=$'\033[0m'

    HOMEBREW_NO_ENV_HINTS=1 brew deps --tree --installed $(brew leaves) |
    while IFS= read -r line; do
        if [[ $line == [[:alpha:]]* ]]; then
            # Top-level Homebrew leaf
            printf '%s%s%s\n' "$green_bold" "$line" "$reset"
        elif [[ $line =~ ^(.*[├└│─]──[[:space:]]*)(.*)$ ]]; then
            # Dim the tree connector, keep package name normal
            printf '%s%s%s%s\n' \
                "$dim" "${match[1]}" "$reset" "${match[2]}"
        else
            printf '%s\n' "$line"
        fi
    done
}

function ls-cust-funcs() {
  local fn

  zmodload zsh/parameter

  {
    echo "| Function Name                  | Defined In                          |"
    echo "|--------------------------------|-------------------------------------|"

    for fn in ${(ok)functions_source}; do
      if [[ ${functions_source[$fn]} == "$HOME/.zsh_custom/"* ]]; then
        printf "| %-30s | %-35s |\n" "$fn" "${functions_source[$fn]/#$HOME/~}"
      fi
    done | sort -t '|' -k3,3 -k2,2
  } | if command -v glow >/dev/null 2>&1; then
    command glow -w0 -
  else
    cat
  fi
}
