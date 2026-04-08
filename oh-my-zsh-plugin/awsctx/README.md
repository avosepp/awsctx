# awsctx oh-my-zsh Plugin

This oh-my-zsh plugin provides completion for the [awsctx](https://github.com/avosepp/awsctx) function.

## Installation

### Using [oh-my-zsh](https://ohmyz.sh/)

1. Clone this repository into your oh-my-zsh custom plugins directory:
   ```bash
   git clone https://github.com/avosepp/awsctx.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/awsctx
   ```

2. Add the plugin to your plugins array in `~/.zshrc`:
   ```zsh
   plugins=(... awsctx)
   ```

3. Source your zshrc file or restart your terminal:
   ```bash
   source ~/.zshrc
   ```

### Manual Installation

1. Copy the `awsctx` directory from this repository to your oh-my-zsh custom plugins directory:
   ```bash
   cp -r path/to/awsctx/oh-my-zsh-plugin/awsctx ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/
   ```

2. Add the plugin to your plugins array in `~/.zshrc`:
   ```zsh
   plugins=(... awsctx)
   ```

3. Source your zshrc file or restart your terminal:
   ```bash
   source ~/.zshrc
   ```

## Usage

Once installed and enabled, the plugin provides tab completion for the `awsctx` command:

```bash
awsctx <TAB>  # Shows available AWS profiles from `aws configure list-profiles`
```

## Requirements

- The awsctx function must be installed and sourced in your shell
- fzf must be installed (for the awsctx function to work properly)
- AWS CLI must be configured with profiles

## How it Works

This plugin provides only the completion function for awsctx. The actual awsctx function must be sourced separately in your shell configuration (e.g., in your ~/.zshrc):

```zsh
source /path/to/awsctx/awsctx
```

The completion uses `aws configure list-profiles` to generate the list of available profiles for tab completion.
