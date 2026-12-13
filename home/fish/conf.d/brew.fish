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
end
