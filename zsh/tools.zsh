# Modern terminal tools — sourced from ~/.zshrc (interactive shells only).
# Colours come from Ghostty's Oxocarbon palette (bat/eza/yazi use ANSI), btop + lazygit have Oxocarbon themes.

# eza: ls with icons + git status
if command -v eza >/dev/null; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -l --icons=auto --git --group-directories-first --time-style=relative'
  alias la='eza -la --icons=auto --git --group-directories-first --time-style=relative'
  alias lt='eza --tree --level=2 --icons=auto --git-ignore'
fi

# bat: syntax-highlighted cat (plain `cat` stays untouched for scripts)
if command -v bat >/dev/null; then
  alias b='bat'
  alias bcat='bat --paging=never'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
fi

# lazygit
command -v lazygit >/dev/null && alias lg='lazygit'

# btop
command -v btop >/dev/null && alias top='btop'

# yazi: `y` opens the file manager and cds into the folder you quit in
if command -v yazi >/dev/null; then
  y() {
    local tmp cwd
    tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

# fastfetch
command -v fastfetch >/dev/null && alias ff='fastfetch'

# atuin: fuzzy, searchable shell history on Ctrl-R (local only; up-arrow left as normal zsh history)
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# glow: render Markdown in the terminal (`md README.md`, or `glow` to browse a folder)
command -v glow >/dev/null && alias md='glow --pager'

# cbonsai: grow a bonsai (live animation, press q to stop)
command -v cbonsai >/dev/null && alias bonsai='cbonsai --live --time=0.02 --infinite'

# cheat: your own cheatsheet (~/.config/cheatsheet/cheatsheet.md)
#   cheat          whole sheet in glow
#   cheat aws      only sections whose heading matches "aws"
#   cheat -e       edit it in Zed
cheat() {
  local f="$HOME/.config/cheatsheet/cheatsheet.md"
  if [[ "$1" == "-e" ]]; then ${=EDITOR:-zed} "$f"; return; fi
  if [[ -z "$1" ]]; then glow --pager "$f"; return; fi
  awk -v q="$*" 'BEGIN{IGNORECASE=1} /^## /{show = (tolower($0) ~ tolower(q))} show' "$f" | glow -
}

# fzf in Oxocarbon (no key-binding integration, so atuin keeps Ctrl-R)
export FZF_DEFAULT_OPTS="--layout=reverse --border=rounded --height=90% \
  --color=bg:-1,bg+:#262626,fg:#f2f4f8,fg+:#f2f4f8,hl:#78a9ff,hl+:#33b1ff \
  --color=prompt:#be95ff,pointer:#ee5396,marker:#42be65,info:#3ddbd9,spinner:#ff7eb6,header:#78a9ff,border:#393939"

# pdf [folder] [search]  — fuzzy-find any PDF/EPUB under a folder (all subfolders) and open it in bookokrat
# msc [search]           — same, over your whole M.Sc. folder (notes, textbooks, thesis);
#                          first copies new/changed files from iCloud "Personal Files/M.Sc." (msc -n skips that)
pdf() {
  local root="${1:-.}" f
  shift 2>/dev/null
  f=$(cd "$root" && find . -type f \( -iname '*.pdf' -o -iname '*.epub' -o -iname '*.djvu' \) -not -path '*/.*' \
        | sed 's|^\./||' | sort \
        | fzf --prompt='󰈦 ' --query="$*" --select-1 --exit-0 \
              --preview 'pdftotext -l 2 -layout {} - 2>/dev/null | head -100' --preview-window=right,55%,wrap) || return
  bookokrat "$root/$f"
}
msc() {
  local d="$HOME/Documents/MSc"
  if [[ $1 == -n ]]; then
    shift
  else
    # One-way copy from iCloud: only new/changed files, never deletes local ones.
    print -P "%F{8}msc: copying new files from iCloud…%f"
    rclone copy "icloud:Personal Files/M.Sc." "$d" --transfers 8 \
      || echo "msc: iCloud copy failed (offline or sign-in expired? try: rclone config reconnect icloud:), using local files"
  fi
  [[ -d $d ]] || { echo "msc: $d is missing - copy the M.Sc. folder there first"; return 1; }
  pdf "$d" "$@"
}

# Work folders: clean clones in ~/dev/work (old clones stay in ~/dev/IotWatt)
alias fe='cd ~/dev/work/iotwatt-frontend'
alias be='cd ~/dev/work/iotwatt-backend'

# dev [search] — fuzzy-pick a project in ~/dev and cd into it (preview: branch, last commits, files)
# Lists git repos up to 4 folders deep, plus top-level folders that contain none.
dev() {
  local d repos
  repos=$(cd ~/dev && find . -mindepth 2 -maxdepth 5 \( -name node_modules -o -name .venv -o -name venv -o -path '*/.claude/*' \) -prune \
            -o -name .git -prune -print 2>/dev/null | sed 's|^\./||; s|/\.git$||')
  d=$({ print -r -- "$repos"
        (cd ~/dev && find . -mindepth 1 -maxdepth 1 -type d -not -name '.*' -not -name '_*' -not -name node_modules | sed 's|^\./||') \
          | while IFS= read -r t; do [[ $'\n'"$repos"$'\n' == *$'\n'"$t"$'\n'* || $'\n'"$repos" == *$'\n'"$t/"* ]] || print -r -- "$t"; done
      } | grep . | sort -fu \
      | fzf --prompt=' ' --query="$*" --select-1 --exit-0 \
            --preview 'p=~/dev/{}; git -C "$p" branch --show-current 2>/dev/null | sed "s/^/ /"; git -C "$p" log --oneline -5 --color=always 2>/dev/null; echo; eza --icons=always --group-directories-first "$p" 2>/dev/null' \
            --preview-window=right,50%) || return
  cd ~/dev/"$d"
}

# review — now a script: ~/.local/bin/review (edits apply in every open terminal at once)
unfunction review 2>/dev/null

# cal: Google Calendar + Tasks in calcure (month; -w week, -d day). Interactive shells only, so
# scripts still get the system /usr/bin/cal.
command -v gcal >/dev/null && alias cal='gcal'
