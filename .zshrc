export PATH="HOME/.cargo/bin:$PATH"
export PATH="$PATH:/home/evarela/.config/Code/User/globalStorage/ms-vscode-remote.remote-containers/cli-bin"

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
alias z='zoxide query -i'
alias ..='z ..'
alias ll='ls -alF'

source /usr/share/fzf/shell/key-bindings.zsh

dcode() {
    # Find all devcontainer.json files up to 5 levels deep from home,
    # get their parent directory, and remove the /.devcontainer part.
    local projects
    projects=$(find ~ -maxdepth 5 -type f -name "devcontainer.json" -printf '%h\n' | sed 's|/.devcontainer||' | sort -u)

    # Pipe the list of projects into fzf for interactive selection.
    local choice
    choice=$(echo "$projects" | fzf --height 40% --reverse --prompt="Select Dev Container Project > ")

    # If a choice was made (i.e., you didn't press Esc), open it.
    if [[ -n "$choice" ]]; then
        echo "Opening $choice in dev container..."
        devcontainer open "$choice"
    fi
}
