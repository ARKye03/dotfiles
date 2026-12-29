#! /usr/bin/env bash

# Core
alias snvim="sudoedit"
alias ndev="nvim ."

#Arch Linux Aliases
alias pacsu="yay --noconfirm --sudoloop -Syu"
alias pacin="sudo pacman -S --noconfirm"
alias yacin="yay -S --noconfirm"
alias pacre="sudo pacman -Rns"
alias yacre="yay -Rns"
function _pac_say() {
	if [ -t 1 ]; then
		printf '\033[1;%sm%s\033[0m %s\n' "$1" "$2" "$3"
	else
		printf '%s %s\n' "$2" "$3"
	fi
}
function _pac_size() {
	numfmt --to=iec-i --suffix=B --format=%.1f "${1:-0}"
}
# Remove orphans (previewed, one prompt), then trim SSDs
function paclean() {
	local orphans targets count total reply
	orphans=$(pacman -Qdtq)
	if [ -z "$orphans" ]; then
		_pac_say 32 "✓" "No orphaned packages"
	else
		# Removal also takes dependencies, so preview pacman's full target list
		targets=$(printf '%s\n' "$orphans" | pacman -Rs --print --print-format '%s %n %v' -) || return
		count=$(printf '%s\n' "$targets" | wc -l)
		total=$(printf '%s\n' "$targets" | awk '{ s += $1 } END { printf "%.0f", s }')
		_pac_say 34 "::" "$count to remove, $(_pac_size "$total")"
		printf '%s\n' "$targets" | sort -rn |
			numfmt --to=iec-i --suffix=B --format=%.1f |
			awk '{ printf "   %9s  %s %s\n", $1, $2, $3 }'
		printf 'Remove? [Y/n] '
		read -r reply || return
		case $reply in
		"" | [Yy]*)
			printf '%s\n' "$orphans" | sudo pacman -Rns --noconfirm - >/dev/null || return
			_pac_say 32 "✓" "Removed $count, freed $(_pac_size "$total")"
			;;
		*) _pac_say 33 "-" "Packages kept" ;;
		esac
	fi

	reply=$(sudo fstrim -av) || return
	printf '%s\n' "$reply" | while IFS= read -r total; do
		[ -n "$total" ] && _pac_say 32 "✓" "Trimmed ${total%% \(*}"
	done
	return 0
}
# Empty the pacman and yay caches, without prompting
function pacache() {
	local dir=/var/cache/pacman/pkg aur="${XDG_CACHE_HOME:-$HOME/.cache}/yay" before after count err
	sudo -v || return
	if [ -e /var/lib/pacman/db.lck ]; then
		_pac_say 31 "✗" "pacman is running (/var/lib/pacman/db.lck exists)" >&2
		return 1
	fi
	before=$(sudo du -sbc "$dir" "$aur" 2>/dev/null | awk 'END { print $1 }')
	count=$(find "$dir" -maxdepth 1 -name '*.pkg.tar*' ! -name '*.sig' | wc -l)

	# pacman can't remove download dirs left by interrupted runs
	sudo find "$dir" -mindepth 1 -maxdepth 1 -type d -name 'download-*' -exec rm -rf {} + || return
	# Not --noconfirm: it answers -Scc with the default, which is No
	# Its prompts go to stderr, so show that only on failure
	if ! err=$(yes | sudo pacman -Scc 2>&1 >/dev/null); then
		printf '%s\n' "$err" >&2
		return 1
	fi
	if [ -n "$(find "$aur" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)" ]; then
		yay -Scca --noconfirm >/dev/null || return
	fi

	after=$(sudo du -sbc "$dir" "$aur" 2>/dev/null | awk 'END { print $1 }')
	_pac_say 32 "✓" "Cleared $count cached packages, freed $(_pac_size $((before - after))) ($(_pac_size "$after") left)"
}

#AstroNvim Aliases
alias avzsh="nvim ~/.dotfiles/.zshrc"
alias avprof="nvim ~/.dotfiles/.profile"
alias avdots="nvim ~/.dotfiles/"
alias avbsh="nvim ~/.dotfiles/.bashrc"
alias avpac="snvim ~/.dotfiles/public/pacman.conf"
alias avbsp="nvim ~/.config/bspwm/bspwmrc"
alias avhyp="pushd ~/.dotfiles/dot-config/hypr/ && nvim . && popd"
alias avsxh="nvim ~/.config/sxhkd/sxhkdrc"
alias avnvim="nvim ~/.dotfiles/dot-config/nvim/"
alias avpic="snvim ~/.config/picom/picom.conf"

#ProtonVPN
alias pvpn="sudo protonvpn c --cc US"
alias pvpc="sudo protonvpn c"
alias pvpd="sudo protonvpn d"

#NMCLI
alias nmli="nmcli device wifi list"
alias nmco="nmcli device wifi connect"
alias nmcomp='nmcli device wifi connect "Mon Palais"'

#OTHERS
alias mkex="chmod +x"
alias ls="eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"
alias lsa="eza -a --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"
alias ll="/usr/bin/ls -al"
alias cdar="cd ~/arch_progs/"
alias codedots="code ~/.dotfiles"
alias codeags="code ~/.dotfiles/dot-config/ags/"
alias zdots="cd ~/.dotfiles/"
alias ztmp="cd /tmp"
alias curl='noglob curl'

# yt-dlp
alias ythd="yt-dlp -f 'bestvideo[height<=720]+bestaudio/best[height<=720]' -o '~/Downloads/Video/%(title)s.%(ext)s'"
alias ytfhd="yt-dlp -f 'bestvideo[height<=1080]+bestaudio/best[height<=1080]' -o '~/Downloads/Video/%(title)s.%(ext)s'"
alias ytmax="yt-dlp -f 'bestvideo+bestaudio' -o '~/Downloads/Video/%(title)s.%(ext)s'"

# Node & Bun
alias ptd="pnpm tauri dev"
alias prd="pnpm run dev"

alias btd="bun tauri dev"
alias brd="bun run dev"

# Ripgrep
alias rgfs='rg --fixed-strings --'

# Git Aliases

# Clone
alias gc="git clone"

# Diff
alias gd="git diff"
alias gds="git diff --staged"
alias gdc="git diff --cached"

# Status
alias gs="git status"
alias gss="git status -s"

# Add
alias ga="git add"
alias gaa="git add --all"

# Commit
alias gcm="git commit -m"

# Checkout and Switch
alias gco="git checkout"
alias gcb="git checkout -b"
alias gsw="git switch"
alias gswc="git switch -c"
alias gswm='git switch $(git_main_branch)'
alias gswd='git switch $(git_develop_branch)'

# Branch
alias gbr="git branch"
alias gbd="git branch -d"

# Bisect
alias gbs="git bisect"
alias gbss="git bisect start"
alias gbc="git bisect continue"
alias gbg="git bisect good"
alias gbb="git bisect bad"
alias gbs="git bisect reset"

# Log
alias glog="git log --oneline --decorate --graph --all"

# Pull
alias gpl="git pull"
alias gplr="git pull --rebase"
alias gplm="git pull origin main"
alias ggpull='git pull origin "$(git_current_branch)"'

# Push
alias gp="git push"
alias gpf!="git push --force"
alias gpsm="git push origin main"
alias ggpush='git push origin "$(git_current_branch)"'

# Fetch
alias gf="git fetch"
alias gfa="git fetch --all --prune"

# Restore
alias gr="git restore"
alias grs="git restore --staged"

# Merge
alias gm="git merge"
alias gmom='git merge origin/$(git_main_branch)'

# Stash
alias gst="git stash"
alias gsta="git stash apply"
alias gstd="git stash drop"
alias gstl="git stash list"
alias gstp="git stash pop"

# Tag
alias gts="git tag -s"
alias gtv="git tag | sort -V"

function git_current_branch() {
	git branch --show-current
}
function gdbat() {
	git diff --name-only --relative --diff-filter=d "$@" | xargs bat --diff
}
function eclean() {
	echo "Are you sure you want to clean the cache and remove old packages?"
	echo "Type 'yes' to continue: "
	read -r yn
	if [ "$yn" = "yes" ]; then
		pacman -Qdtq | sudo pacman -Rns -
		pacman -Qqd | sudo pacman -Rsu -
		yay -Scc --noconfirm
		sudo paccache -rk0
	else
		echo "Aborted."
	fi
}

#.Net Aliases
alias dn='dotnet new'
alias dr='dotnet run'
alias dt='dotnet test'
alias dw='dotnet watch'
alias dwr='dotnet watch run'
alias dwt='dotnet watch test'
alias ds='dotnet sln'
alias da='dotnet add'
alias dp='dotnet pack'
alias dng='dotnet nuget'
alias db='dotnet build'

# Make Aliases
alias mkr='make run'
alias mkp='make prune'
alias mkc='make create'

# Rust Aliases
alias cg='cargo'
alias cgc='cargo check'
alias cgr='cargo run'
alias cgb='cargo build'
alias cgbr='cargo build --release'

# Angular Aliases
alias ngs='ng serve'
alias ngso='ng serve --open'
alias nggc='ng generate component'

export PATH="$PATH:$HOME/.local/share/coursier/bin"

GOPATH=$(go env GOPATH)
export PATH=$PATH:$GOPATH/bin

GPG_TTY=$(tty)
export GPG_TTY

alias stowd="stow -R --dotfiles --no-folding ."
# add-skill npx skills add <url> [--skill name]  (quoted single string also works)
add-skill() {
	[ $# -eq 1 ] && eval "set -- $1"
	case $1 in npx | pnpx | bunx) shift ;; esac
	bunx --bun "$@" -y -p -a claude-code
}

alias claude-sonnet="claude --model sonnet"
alias claude-fable="claude --model fable"
alias claude-haiku="claude --model haiku"
alias hestia="claude --advisor opus --model sonnet --effort high"
