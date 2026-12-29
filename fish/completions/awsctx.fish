complete -c awsctx -f
complete -c awsctx -s u -d 'Unset exported AWS credentials'
complete -c awsctx -n 'test (count (string match -v -- -u (commandline -opc))) -eq 1' -a '(aws configure list-profiles)' -d Profile
