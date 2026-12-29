# Usage: awsctx [-u] [profile | -]
#   -u  unset exported AWS credentials that would override the selected profile
function awsctx --description 'Switch AWS profiles in the current shell'
    set -l unset_creds
    if test "$argv[1]" = -u
        set unset_creds 1
        set -e argv[1]
    end
    set -l profile $argv[1]
    set -l previous $AWS_PROFILE

    if test "$profile" = -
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
            printf '\e[31merror\e[0m: failed to switch context: no profile exists with the name: "%s"\n' "$profile" >&2
            return 2
        end
    end

    set -gx AWS_PROFILE $profile
    # Keep the previous profile when the current one is selected again
    if test "$AWS_PROFILE" != "$previous"
        set -gx OLD_AWS_PROFILE $previous
    end

    # Exported credentials take precedence over AWS_PROFILE
    if test -n "$unset_creds"
        set -eg AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
    end
    if test -n "$AWS_ACCESS_KEY_ID"
        printf '\e[33mwarning\e[0m: AWS_ACCESS_KEY_ID is set and overrides profile "%s". ' "$AWS_PROFILE" >&2
        if set -qU AWS_ACCESS_KEY_ID
            # Saved for every fish session, so leave removing it to the user
            printf 'It is a universal variable. Run \'set -eU AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN\' to remove it.\n' >&2
        else
            printf 'Run \'awsctx -u %s\' to unset exported credentials.\n' "$AWS_PROFILE" >&2
        end
    end

    # verify, returning non-zero if login fails
    aws sts get-caller-identity >/dev/null 2>&1; or aws sso login --profile "$AWS_PROFILE"
end
