# Records demo/demo.gif. Run from the root of the repository: vhs demo/demo.tape
Output demo/demo.gif

Require fzf

Set Shell zsh
Set FontFamily "JetBrains Mono, JetBrainsMono Nerd Font Mono, Menlo"
Set FontSize 20
Set Width 1120
Set Height 440
Set Padding 28
Set Theme "Catppuccin Mocha"
Set TypingSpeed 70ms
Set Framerate 30

Hide
Type "unset AWS_PROFILE OLD_AWS_PROFILE AWS_ACCESS_KEY_ID FZF_DEFAULT_OPTS FZF_DEFAULT_COMMAND" Enter
Type "export PATH=$PWD/demo/bin:$PATH && source ./awsctx" Enter
Type "setopt promptsubst; PROMPT='%F{yellow}${AWS_PROFILE:-no profile}%f %F{blue}❯%f '" Enter
Type "clear" Enter
Sleep 500ms
Show

Sleep 800ms
Type "awsctx"
Sleep 400ms
Enter
Sleep 1500ms
Type@180ms "prod"
Sleep 1200ms
Enter
Sleep 1500ms

Type "awsctx staging"
Sleep 400ms
Enter
Sleep 1300ms

Type "awsctx -"
Sleep 400ms
Enter
Sleep 1500ms

Type "awsctx prod-amdin"
Sleep 400ms
Enter
Sleep 3s
