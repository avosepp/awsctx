<div align="center">

# awsctx

**A braindead-simple AWS profile switcher for zsh, bash and fish.**

[![Release](https://img.shields.io/github/v/release/avosepp/awsctx?style=flat-square&color=FF9900)](https://github.com/avosepp/awsctx/releases)
[![Homebrew](https://img.shields.io/badge/Homebrew-avosepp%2Ftap-FBB040?style=flat-square&logo=homebrew&logoColor=black)](https://github.com/avosepp/homebrew-tap)
![Shells](https://img.shields.io/badge/shell-zsh_%7C_bash_%7C_fish-4EAA25?style=flat-square)
[![License](https://img.shields.io/github/license/avosepp/awsctx?style=flat-square&color=blue)](LICENSE)

[Install](#install) ·
[Usage](#usage) ·
[How it works](#how-it-works) ·
[Without Homebrew](#without-homebrew)

<img src="demo/demo.gif" width="800" alt="Picking an AWS profile from a list, switching to another, switching back, and an unknown profile being rejected">

<sub>The prompt here is set up to show the current profile. <code>awsctx</code> itself stays quiet unless something needs your attention.</sub>

</div>

---

```bash
awsctx          # pick a profile from a list
awsctx prod     # or go straight to one
awsctx -        # and switch back
```

- **Quick to switch.** Search your profiles with fzf, or complete their names with <kbd>Tab</kbd>.
- **Signs you in.** Checks your credentials after each switch, and runs `aws sso login` if an SSO profile needs it.
- **Catches mistakes.** Rejects unknown profiles, and warns you when exported credentials would override your choice.
- **Safe to chain.** `awsctx prod && terraform plan` stops if the login fails.

## Install

```bash
brew install avosepp/tap/awsctx
```

Then load it in your shell:

| Shell | What to add |
| --- | --- |
| **zsh** | `source "$(brew --prefix)/opt/awsctx/share/awsctx/awsctx.sh"` in `~/.zshrc` |
| **bash** | `source "$(brew --prefix)/opt/awsctx/share/awsctx/awsctx.sh"` in `~/.bashrc` |
| **fish** | Nothing, if you installed fish with Homebrew |

You also need the [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) with at least one profile. Homebrew installs [fzf](https://github.com/junegunn/fzf) for you.

<details>
<summary><b>fish was not installed with Homebrew</b></summary>

Add this to `~/.config/fish/config.fish`:

```fish
set -p fish_function_path (brew --prefix)/share/fish/vendor_functions.d
set -p fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
```

</details>

<details>
<summary><b>Tab completion does not work in zsh or bash</b></summary>

See [Homebrew Shell Completion](https://docs.brew.sh/Shell-Completion). In zsh, `brew shellenv` has to run before `compinit` or Oh My Zsh.

</details>

## Usage

| Command | What it does |
| --- | --- |
| `awsctx` | Pick a profile with fzf |
| `awsctx <profile>` | Switch to a profile |
| `awsctx -` | Switch back to the previous profile |
| `awsctx --clear` | Stop using a profile |
| `awsctx --current` | Show the current profile |
| `awsctx --sso-login` | Sign in to the current profile again with SSO |
| `awsctx --help` | Show help |
| `awsctx --version` | Show the version |
| `man awsctx` | Read the manual, if you installed with Homebrew |

Add `-u` before a profile, `-`, `--clear` or `--sso-login` to also unset exported AWS credentials, such as `awsctx -u prod`.

> [!NOTE]
> Exported credentials such as `AWS_ACCESS_KEY_ID` take precedence over `AWS_PROFILE`, so you could be using a different account than you expect. `awsctx` warns you when they are set. Use `-u` to unset them.

> [!TIP]
> If another tool says your SSO session has expired but `awsctx` does not sign you in, run `awsctx --sso-login`. The AWS CLI caches credentials for each profile, and they can keep working after the session expires, so the check still passes.

## How it works

```mermaid
flowchart LR
    A["Choose a profile"] --> B["Set AWS_PROFILE"]
    B --> C{"Credentials valid?"}
    C -- yes --> D["Ready"]
    C -- no --> E{"SSO profile?"}
    E -- yes --> F["aws sso login"]
    E -- no --> G["Show the AWS error"]
```

It asks the AWS CLI for everything, including your profile names and whether a profile uses SSO. It never reads your AWS config files itself. If your credentials still do not work, it returns a non-zero exit status.

`awsctx` is a shell function rather than a program, because a program cannot change the environment of the shell that started it. The switch applies to your current shell and anything you run from it. Other terminals keep their own profile.

## Without Homebrew

Install [fzf](https://github.com/junegunn/fzf#installation) and the AWS CLI, then follow the steps for your shell.

<details>
<summary><b>zsh</b></summary>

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

</details>

<details>
<summary><b>bash</b></summary>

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

</details>

<details>
<summary><b>fish</b></summary>

```fish
mkdir -p ~/.config/fish/functions ~/.config/fish/completions
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/fish/functions/awsctx.fish -o ~/.config/fish/functions/awsctx.fish
curl -fsSL https://raw.githubusercontent.com/avosepp/awsctx/main/fish/completions/awsctx.fish -o ~/.config/fish/completions/awsctx.fish
```

fish loads both files automatically.

</details>

## Development

`tests/run` runs the same scenarios in zsh, bash and fish, and compares the results. It uses a stand-in for the AWS CLI, so it needs no AWS account. After an intended change in behavior, run `tests/run --update` and review the diff.

## License

[MIT](LICENSE)
