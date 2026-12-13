# From the halostatue/fish-brew plugin, v4.0.0: its conf.d/halostatue_fish_brew.fish.

# Find Homebrew via a known prefix.
if not command --query brew
    set --local prefixes $HOME/.brew $HOME/.linuxbrew /opt/homebrew /usr/local

    for prefix in $prefixes
        test -x $prefix/bin/brew
        or continue

        set --prepend PATH $prefix/bin
        break
    end
end

if command --query brew
    set --local __brew_prefix (brew --prefix)

    if ! contains -- {$__brew_prefix}/bin $fish_user_paths
        fish_add_path --append --move --path \
            {$__brew_prefix}/bin \
            /usr/local/bin \
            /usr/bin \
            /bin \
            {$__brew_prefix}/sbin \
            /usr/local/sbin \
            /usr/sbin \
            /sbin
    end

    # Local, not from fish-brew: Nix's fish does not read Homebrew's vendor completions,
    # as Homebrew's own fish did. They go before the generated ones, as in Homebrew's fish.
    set --local __brew_completions {$__brew_prefix}/share/fish/vendor_completions.d
    if test -d $__brew_completions; and not contains -- $__brew_completions $fish_complete_path
        set --global fish_complete_path \
            (string match --invert -- '*generated_completions*' $fish_complete_path) \
            $__brew_completions \
            (string match -- '*generated_completions*' $fish_complete_path)
    end
end
