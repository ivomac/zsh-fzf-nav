# FZF Nav Plugin

A zsh plugin that defines an interactive file/directory navigator using fzf. Offers multiple navigation modes, git integration, and customizable actions.

## Usage

### Examples

1. **Basic file navigation**:
  - Search for a file/directory.
  - Press Enter to cd to the directory/file's parent and open it with `$FZF_NAV_OPEN`.

![search](https://github.com/user-attachments/assets/970711a1-5b0a-495e-bdaf-522741577bbf)

2. **Git repository management**:
   - Press Ctrl+G to switch to git mode.
   - Press Ctrl+G again to refresh remote refs and see repositories with status.
   - Press Ctrl+U on a repository to run the configured user opener.

![git-mode](https://github.com/user-attachments/assets/5c8e8c0d-1a2c-4283-b928-6e22869bb911)

### Navigation Modes

The plugin supports several modes that you can switch between:

- **Search Mode** (default): Shows all files and directories.
- **Files Mode**: Shows only files.
- **Directories Mode**: Shows only directories.
- **Grep Mode**: Search within file contents as the query changes. An empty
  query shows no matches.
- **Git Mode**: List git repositories.
- **Status Mode**: Refresh remote refs and stream status rows as repositories
  are checked. Runs up to twice the online processor count in parallel, capped
  at 16 workers. Processes up to 1,000 repositories. Repositories without
  reportable status items appear as clean. Reports remote update failures.
  Ahead and behind counts may use cached refs.
- **User Mode**: Mode supplied by the user.

### Key Bindings

#### Mode Switching:
- `Ctrl+F`: Cycle through Search → Directories → Files.
- `Ctrl+R`: Switch to Grep mode.
- `Ctrl+G`: Cycle through Git → Status modes.
- `Ctrl+T`: Switch to User mode (`fzf-nav-mode-user`).

#### Actions:
- `Enter`: Change to the selected directory, or the selected file's parent, and run `$FZF_NAV_OPEN` in the parent shell with a numeric second field when present. Exits fzf.
- `Ctrl+O`: Open the selection from its directory without changing the shell directory or exiting.
- `Ctrl+U`: Run the user opener from the selection's directory without changing the shell directory or exiting.
- `Ctrl+D`: Open the selection in a detached terminal.

## Installation

### Prerequisites

- **Needed**:
  * [fzf](https://github.com/junegunn/fzf) - fuzzy finder
  * [fd](https://github.com/sharkdp/fd) - faster find
  * [ripgrep](https://github.com/BurntSushi/ripgrep) - faster grep
- **Recommended**:
  * Nerd-fonts compatible font.
- **Default preview requirements**:
  * `file` - detect file encoding
  * [bat](https://github.com/sharkdp/bat) - show file contents
  * [eza](https://github.com/eza-community/eza) - show directory contents
- **Optional**:
  * [yazi](https://github.com/sxyazi/yazi) - file opener
  * [lazygit](https://github.com/jesseduffield/lazygit) - Git TUI

### Loading

```bash
# Download plugin
folder="$ZDOTDIR/plugins/zsh-fzf-nav" 
if [[ ! -d "$folder" ]]; then
  git clone --depth 1 "https://github.com/ivomac/zsh-fzf-nav" "$folder"
fi

# Load plugin
source "$folder/zsh-fzf-nav.plugin.zsh"
```

### Binding

The plugin defines a single entry point `_fzf-nav` to launch the menu. Bind it as you wish.

#### Super-tab

Open the menu with `<Tab>` when command line is empty, regular Tab otherwise.
Use `zle fzf-tab-complete` instead of `zle expand-or-complete` when fzf-tab is
installed.

```bash
function fzf-nav() {
  if [[ -z "$BUFFER" ]]; then
    zle _fzf-nav
  else
    zle expand-or-complete
  fi
}
zle -N fzf-nav

bindkey '^I' fzf-nav # Tab
```

### Configuration

```bash
export FZF_NAV_OPEN="nnn"       # Required opener command
export FZF_NAV_TERMCMD="foot"   # Terminal command that accepts -e for Ctrl+D
```

`FZF_NAV_PREVIEW` defaults to `scripts/preview.zsh`. `FZF_NAV_SEPARATOR`
defaults to `◇` and separates grep result fields. `FZF_NAV_FD_OPTS` customizes
file and repository searches. `FZF_NAV_RG_OPTS` customizes content searches.
Both accept Zsh arrays. Each array element is passed as one command argument.
Do not include literal quote characters inside an array element. Scalar values
are interpreted as shell text. Grep rows include a filename and line number.
`FZF_NAV_USER_OPEN` selects the Ctrl+U command, which receives the selected
path and the row's second field when present. `FZF_NAV_USER_MODE` supplies rows
for Ctrl+T, with the selected path in the first field.

Share content ignore patterns between `fd` and ripgrep with a Zsh array:

```zsh
FZF_NAV_IGNORE_GLOBS=('**/.git/**' '**/.cache/**')
export FZF_NAV_FD_OPTS=(
  --hidden
  --no-ignore
  "--exclude=**/cache"
  "--exclude=**/.cache"
  "${(@)FZF_NAV_IGNORE_GLOBS/#/--exclude=}"
)
export FZF_NAV_RG_OPTS=(
  --hidden
  --no-ignore
  --smart-case
  "${(@)FZF_NAV_IGNORE_GLOBS/#/--glob=!}"
)
```

### Look

The menu does not set any look and theme options and will use those in `FZF_DEFAULT_OPTS`. For the gifs above I used:

```bash
export FZF_DEFAULT_OPTS="\ 
--ansi \
--height=100% \
--input-border=bottom \
--header-border=bottom \
--pointer='█' \
--marker='█' \
--input-label-pos='0:top' \
--info=inline-right \
--preview-window='right:50%:border-left:wrap:<60(down:60%:border-top:wrap)' \
--tiebreak='begin,length' \
--tabstop=2 \
--reverse \
--bind='change:top' \
--bind='tab:toggle-out' \
--bind='ctrl-t:toggle-all' \
--bind='ctrl-s:jump' \
--bind='ctrl-y:execute-silent:wl-copy {}' \
--bind='ctrl-\\:toggle-preview' \
"
```
