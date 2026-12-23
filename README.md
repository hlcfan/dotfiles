# dotfiles

## Install agent instructions and skills

Run `./install-agents.sh` from the repository root. Requires Bash and rsync.

| Agent | Global instructions | User skills |
| --- | --- | --- |
| Codex | `${CODEX_HOME:-$HOME/.codex}/AGENTS.md` | `~/.agents/skills/` |
| Claude Code | `~/.claude/CLAUDE.md` | `~/.claude/skills/` |

Edit the shared instructions in `AGENTS.md` or skills under `.agents/skills/`, then rerun the script.
The script overwrites the instruction files and refreshes each included skill.
It preserves unrelated skill folders and leaves global skill registries untouched.
Removing a skill from this repository does not remove its installed copies.

## Link the input and Omarchy bar config

From the repository root, link each file into `~/.config`. Existing files are kept with a `~` suffix.

    mkdir -p ~/.config/hypr ~/.config/omarchy
    ln -sb "$PWD"/.config/hypr/* ~/.config/hypr/
    ln -sb "$PWD"/.config/omarchy/shell.json ~/.config/omarchy/

Omarchy provides the other Hyprland files, and `./macos-keybindings/install.sh` adds the lines it needs to them.

## Install macOS shortcuts on Omarchy

Run `./macos-keybindings/install.sh`. See [macOS shortcuts on Omarchy](macos-keybindings/README.md) for the shortcuts and the uninstall steps.

## Add generic password

    security add-generic-password -a ${USER} -s playground -w $(pwgen)
