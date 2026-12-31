function awsctx --description 'Switch AWS profiles in the current shell'
    if contains -- "$argv[1]" -h --help
        printf '%s\n' \
            'Switch AWS profiles in the current shell' \
            '' \
            'Usage: awsctx [-u] [<profile> | - | --clear]' \
            '' \
            '  awsctx              Pick a profile with fzf' \
            '  awsctx <profile>    Switch to a profile' \
            '  awsctx -            Switch back to the previous profile' \
            '  awsctx --clear      Stop using a profile' \
            '  awsctx --current    Show the current profile' \
            '  awsctx --sso-login  Sign in to the current profile again with SSO' \
            '' \
            'Options:' \
            '  -u                  Also unset exported AWS credentials, which override the profile' \
            '  -h, --help          Show this help' \
            '  --version           Show the version'
        return 0
    end
    if test "$argv[1]" = --version
        echo 'awsctx 1.4.0'
        return 0
    end
    set -l unset_creds
    if test "$argv[1]" = -u
        set unset_creds 1
        set -e argv[1]
    end
    set -l profile $argv[1]
    set -l previous $AWS_PROFILE
    set -l show_current
    set -l sso_login

    if test "$profile" = --clear
        set profile
    else if test "$profile" = --current
        if test -z "$AWS_PROFILE"
            echo 'No profile is set' >&2
            return 1
        end
        set show_current 1
        set profile $AWS_PROFILE
        printf '%s\n' "$AWS_PROFILE"
    else if test "$profile" = --sso-login
        if test -z "$AWS_PROFILE"
            echo 'No profile is set' >&2
            return 1
        end
        set sso_login 1
        set profile $AWS_PROFILE
    else if test "$profile" = -
        # Switch back to the previous profile
        if test -z "$OLD_AWS_PROFILE"
            printf '\e[31merror\e[0m: No previous context.\n' >&2
            return 2
        end
        set profile $OLD_AWS_PROFILE
    else
        if test -z "$profile"
            if not command -q fzf
                printf '\e[31merror\e[0m: fzf is not installed. Try \'brew install fzf\'\n' >&2
                return 2
            end
            set profile (aws configure list-profiles | fzf --height=40%)
            if test $status -ne 0
                printf '\e[31merror\e[0m: No selection made\n' >&2
                return 2
            end
        end
        if not contains -- "$profile" (aws configure list-profiles)
            if string match -q -- '-*' "$profile"
                printf '\e[31merror\e[0m: unknown option: %s. Run \'awsctx --help\' to see the options.\n' "$profile" >&2
                return 2
            end
            printf '\e[31merror\e[0m: failed to switch context: no profile exists with the name: "%s"\n' "$profile" >&2
            return 2
        end
    end

    if test -n "$profile"
        set -gx AWS_PROFILE $profile
    else
        set -eg AWS_PROFILE
    end
    # Keep the previous profile when the current one is selected again
    if test "$AWS_PROFILE" != "$previous"
        set -gx OLD_AWS_PROFILE $previous
    end

    # Exported credentials take precedence over AWS_PROFILE
    if test -n "$unset_creds"
        set -eg AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
    end
    if test -n "$AWS_ACCESS_KEY_ID" -a -n "$AWS_PROFILE"
        printf '\e[33mwarning\e[0m: AWS_ACCESS_KEY_ID is set and overrides profile "%s". ' "$AWS_PROFILE" >&2
        if set -qU AWS_ACCESS_KEY_ID
            # Saved for every fish session, so leave removing it to the user
            printf 'It is a universal variable. Run \'set -eU AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN\' to remove it.\n' >&2
        else
            printf 'Run \'awsctx -u %s\' to unset exported credentials.\n' "$AWS_PROFILE" >&2
        end
    end

    # Nothing to verify after --clear or --current
    if test -z "$AWS_PROFILE" -o -n "$show_current"
        return 0
    end

    # verify, returning non-zero if the credentials do not work
    set -l sts_error
    # Not for --sso-login, because cached role credentials can still work after the SSO session expires
    if test -z "$sso_login"
        set sts_error (aws sts get-caller-identity 2>&1 >/dev/null)
        and return 0
    end
    # Signing in only helps if the profile uses SSO and exported credentials do not override it
    if test -n "$sso_login" -o -z "$AWS_ACCESS_KEY_ID"
        and begin
            aws configure get sso_session --profile="$AWS_PROFILE" >/dev/null 2>&1
            or aws configure get sso_start_url --profile="$AWS_PROFILE" >/dev/null 2>&1
        end
        aws sso login --profile="$AWS_PROFILE"
    else if test -n "$sso_login"
        printf '\e[31merror\e[0m: profile "%s" does not use SSO\n' "$AWS_PROFILE" >&2
        return 1
    else
        printf '%s\n' $sts_error >&2
        return 1
    end
end
