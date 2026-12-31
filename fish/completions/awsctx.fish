complete -c awsctx -f
complete -c awsctx -s u -d 'Also unset exported AWS credentials'
complete -c awsctx -l clear -d 'Stop using a profile'
complete -c awsctx -l current -d 'Show the current profile'
complete -c awsctx -l sso-login -d 'Sign in to the current profile again with SSO'
complete -c awsctx -s h -l help -d 'Show help'
complete -c awsctx -l version -d 'Show the version'
complete -c awsctx -n 'test (count (string match -v -- -u (commandline -opc))) -eq 1' -a '(aws configure list-profiles)' -d Profile
