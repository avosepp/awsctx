# awsctx

Switch AWS profiles in your current shell. Works in zsh, bash and fish.

## Usage

| Command | What it does |
| --- | --- |
| `awsctx` | Pick a profile with fzf |
| `awsctx <profile>` | Switch to a profile |
| `awsctx -` | Switch back to the previous profile |
| `awsctx -u [profile \| -]` | Switch, and unset exported AWS credentials |

`awsctx` sets `AWS_PROFILE`, then checks your credentials. If the check fails, it runs `aws sso login` for that profile. It returns a non-zero status if the login fails, so `awsctx prod && terraform plan` stops there.

Exported credentials such as `AWS_ACCESS_KEY_ID` take precedence over `AWS_PROFILE`. `awsctx` warns you when they are set. Use `-u` to unset them.

## Requirements

- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), with at least one profile configured
- [fzf](https://github.com/junegunn/fzf), for the profile picker

## Install

### Homebrew

```bash
brew install avosepp/tap/awsctx
```

**zsh and bash:** `awsctx` is a shell function, so your shell has to load it. Add this to `~/.zshrc` or `~/.bashrc`:

```bash
source "$(brew --prefix)/opt/awsctx/share/awsctx/awsctx.sh"
```

**fish:** nothing to add if you installed fish with Homebrew. Otherwise, add this to `~/.config/fish/config.fish`:

```fish
set -p fish_function_path (brew --prefix)/share/fish/vendor_functions.d
set -p fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
```

If tab completion does not work in zsh or bash, see [Homebrew Shell Completion](https://docs.brew.sh/Shell-Completion). In zsh, `brew shellenv` has to run before `compinit` or Oh My Zsh.

### Without Homebrew

#### zsh

```zsh
mkdir -p ~/.zsh/completions
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/awsctx -o ~/.zsh/awsctx.zsh
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/_awsctx -o ~/.zsh/completions/_awsctx
```

Add this to `~/.zshrc`. If you use Oh My Zsh, put the `fpath` line before it loads and leave out the `compinit` line.

```zsh
fpath=(~/.zsh/completions $fpath)
autoload -Uz compinit && compinit
source ~/.zsh/awsctx.zsh
```

#### bash

```bash
mkdir -p ~/.bash
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/awsctx -o ~/.bash/awsctx.sh
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/bash_completion.sh -o ~/.bash/awsctx_completion.sh
```

Add this to `~/.bashrc`:

```bash
source ~/.bash/awsctx.sh
source ~/.bash/awsctx_completion.sh
```

#### fish

```fish
mkdir -p ~/.config/fish/functions ~/.config/fish/completions
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/fish/functions/awsctx.fish -o ~/.config/fish/functions/awsctx.fish
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/fish/completions/awsctx.fish -o ~/.config/fish/completions/awsctx.fish
```

fish loads both files automatically.

## License

[MIT](LICENSE)
