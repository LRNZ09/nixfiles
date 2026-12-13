# From the halostatue/fish-brew plugin, v4.0.0: its conf.d/halostatue_fish_brew.fish.
# Its licence, from LICENCE.md at that tag, covers the parts not marked as local:
#
# SPDX-License-Identifier: MIT
#
# `halostatue/fish-brew` is copyright © 2020-2026 Austin Ziegler and is licensed
# under the MIT license.
#
# Permission is hereby granted, free of charge, to any person obtaining a copy of
# this software and associated documentation files (the "Software"), to deal in
# the Software without restriction, including without limitation the rights to
# use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
# the Software, and to permit persons to whom the Software is furnished to do so,
# subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
# FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
# COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
# IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
# CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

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
