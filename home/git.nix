# Git: ~/.config/git/config and ~/.config/git/ignore.
# This file holds no identity. The private flake writes config-local (and config-work on a
# work Mac), and adds the includes that switch the work-term guard off in its own folders.
#
# Option sources, all in nix-community/home-manager at release-26.11:
#   programs.git (settings, ignores, includes): modules/programs/git.nix.
#   The includes render after all the settings. An include switches a hook off with
#   hook.<name>.enabled, which works wherever it renders.
{ config, lib, ... }:
let
  inherit (config.nixfiles) gitleaks;
  # Git joins a line that ends in a backslash with the next line. This does the same,
  # so each hook command keeps its line breaks here and git gets one line.
  joinLines = lib.replaceStrings [ "\\\n" ] [ "" ];

  # The scan for work terms, after gitleaks' own scan of a change. That one skips lock files,
  # SVGs and more, because its secret rules give false alarms there. It also sees only what
  # git's diff shows: nothing of a file marked -diff, say. `terms <git command>` reads the
  # change as text and uses only the rules that work.toml itself holds (with no --enable-rule,
  # gitleaks uses all rules). A personal Mac skips it. When it finds nothing, it prints
  # nothing.
  # tr makes UTF-16 readable. awk keeps the added lines and the new file names (only the
  # `diff --git` line names an empty new file), not the `+++` line, which names each edited
  # file. It puts an empty line after each, because gitleaks splits long input at empty
  # lines: without one, a term on the split got through.
  terms = joinLines ''
    set -o pipefail; terms() { [ "$rules" = default ] || \
    "$@" --text --no-color --no-ext-diff --no-textconv | \
    LC_ALL=C tr -d '\000' | \
    LC_ALL=C awk '/^diff --git /{name=$0;head=1;next} /^@@ /{head=0} head&&/^\+/{next} /^new file mode /{$0=name} /^(\+|diff --git |(rename|copy) to )/{print $0 "\n"}' | \
    ${gitleaks} stdin $(sed -nE 's/^ *id *= *.(.+).$/--enable-rule=\1/p' ~/.config/gitleaks/"$rules".toml) \
    --log-level=error --no-banner --redact -v --ignore-gitleaks-allow -c ~/.config/gitleaks/"$rules".toml 2>&1 || \
    echo "gitleaks: this scan names no file. Look for an error from git above, then in file names, lock files, images and files marked -diff."; };'';
in
{
  # The gitleaks that the guard's hooks run. checks/guard.nix sets nixpkgs' gitleaks.
  options.nixfiles.gitleaks = lib.mkOption {
    type = lib.types.str;
    default = "/opt/homebrew/bin/gitleaks";
  };

  config.programs.git = {
    enable = true;
    # Homebrew installs git (modules/homebrew.nix), so home-manager installs none.
    package = null;

    settings = {
      # Core defaults and UI
      advice = {
        skippedCherryPicks = false;
        mergeConflict = false;
      };
      color.ui = "auto";
      column.ui = "auto";
      core.editor = "zed --wait";
      help.autocorrect = "prompt";
      init.defaultBranch = "main";

      # Branching, history, and commit flow
      branch = {
        sort = "-committerdate";
        autoSetupMerge = "simple";
      };
      tag.sort = "version:refname";
      pull.rebase = true;
      push = {
        autoSetupRemote = true;
        followTags = true;
      };
      fetch = {
        prune = true;
        all = true;
      };
      rebase = {
        autoStash = true;
        autoSquash = true;
        updateRefs = true;
      };
      rerere = {
        enabled = true;
        autoupdate = true;
      };
      commit.verbose = true;

      # The name and email are in config-local, not here. Some tools read
      # `git config --global --get user.email`, which skips include files. They copy
      # the result into GIT_AUTHOR_* and GIT_COMMITTER_*, and those variables
      # override the name and email that an include below sets. This file holds
      # no email, so such tools find none.
      user.useConfigOnly = true;

      # Aliases
      # fixup <commit>: commit staged changes as a fixup for <commit>, then immediately
      # autosquash-rebase them in with no editor prompt. <commit> is resolved to a
      # SHA up front so relative refs (HEAD~3, a branch name, ...) still point at the
      # right commit after `git commit` moves HEAD.
      alias.fixup = ''!f() { [ -z "$1" ] && { echo 'usage: git fixup <commit>' >&2; exit 1; }; hash=$(git rev-parse --verify "$1^{commit}") && git commit --fixup "$hash" && GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash "$hash^"; }; f'';

      # Diff and merge tooling
      diff = {
        tool = "default-difftool";
        algorithm = "histogram";
        colorMoved = "plain";
        mnemonicPrefix = true;
        renames = true;
        lockb = {
          textconv = "bun";
          binary = true;
        };
      };
      difftool.default-difftool.cmd = "zed --wait --diff $LOCAL $REMOTE";
      merge.tool = "default-mergetool";
      mergetool.default-mergetool = {
        cmd = "zed --wait --merge $REMOTE $LOCAL $BASE $MERGED";
        trustExitCode = false;
      };

      # Credentials and host rewrites
      # Every git (Apple's /usr/bin/git and Homebrew's) runs the same Apple-signed
      # keychain helper. Each store resets the item's keychain partition list to the
      # writing binary, so two helpers taking turns re-prompt forever, and Homebrew's
      # ad-hoc-signed copy changes identity on every upgrade. The empty `helper`
      # clears the `osxkeychain` that Apple git adds from its own system config.
      # The section without a URL renders before the URL sections, as in the old file.
      credential = {
        helper = [
          ""
          "cache --timeout 21600" # six hours
          "/Library/Developer/CommandLineTools/usr/libexec/git-core/git-credential-osxkeychain"
          # Must stay last: stored credentials are checked before a new browser login.
          # Full path: Homebrew runs git with a PATH that leaves out /opt/homebrew/bin,
          # so a bare `oauth` is not found during `brew tap` and `brew update`.
          "/opt/homebrew/bin/git-credential-oauth"
        ];

        # GitHub HTTPS auth via gh's token. Full path, as for git-credential-oauth: an
        # app started from the Dock gets a PATH without /opt/homebrew/bin. The empty
        # `helper` first clears the inherited keychain helper so gh wins for this host.
        "https://github.com".helper = [
          ""
          "!/opt/homebrew/bin/gh auth git-credential"
        ];
        "https://gist.github.com".helper = [
          ""
          "!/opt/homebrew/bin/gh auth git-credential"
        ];
      };

      url = {
        "https://bitbucket.org/".insteadOf = [
          "ssh://git@bitbucket.org/"
          "ssh://git@ssh.bitbucket.org/"
          "git@bitbucket.org:"
          "git@ssh.bitbucket.org:"
        ];
        "git+https://bitbucket.org/".insteadOf = [
          "git+ssh://git@bitbucket.org/"
          "git+ssh://git@ssh.bitbucket.org/"
        ];
        "https://github.com/".insteadOf = [
          "git@github.com:"
          "ssh://git@github.com/"
        ];
      };

      hook = {
        # The work-term guard, gitleaks, in every repo: refuses a commit or push that
        # holds a secret. On a work Mac, it also refuses one that names a term on the
        # private work list. Each hook picks its rules file. Only a work Mac has
        # ~/.config/git/config-work. There, the hooks use ~/.config/gitleaks/work.toml,
        # the work terms plus default.toml's rules. If work.toml is missing, gitleaks
        # fails and git refuses. Any other Mac uses ~/.config/gitleaks/default.toml,
        # gitleaks' built-in secret rules. config-work switches the guard off in work
        # repos (see the includes below). The private flake writes config-work, and it
        # adds an include for each other folder where the guard is off.
        # bin/gitleaks-hooks.bats tests these hooks.
        gitleaks-msg = {
          event = "commit-msg";
          command = joinLines ''
            rules=default; [ -e ~/.config/git/config-work ] && rules=work; \
            ${gitleaks} dir --no-banner --redact -v --ignore-gitleaks-allow -c ~/.config/gitleaks/"$rules".toml'';
        };

        # It ends in `:` because git appends "$@" to the command.
        gitleaks-staged = {
          event = "pre-commit";
          command = joinLines ''
            rules=default; [ -e ~/.config/git/config-work ] && rules=work; \
            ${gitleaks} git --staged --no-banner --redact -v --ignore-gitleaks-allow -c ~/.config/gitleaks/"$rules".toml || exit 1; \
            ${terms} out=$(terms git diff --cached); \
            [ -z "$out" ] || { printf '%s\n' "$out" >&2; exit 1; }; :'';
        };

        # Each pushed commit the remote lacks, as .lefthook/pre-push/gitleaks.sh does
        # (its comments say why each part is there), and their headers and messages, which
        # `gitleaks git` never reads: a cherry-pick, am or rebase runs no commit-msg
        # hook. With a word such as Sourcegraph near, gitleaks takes a commit hash for a
        # key, so sed drops the hash lines.
        # The name of a branch or tag counts too, when the remote does not have it yet.
        # `git show` adds the message of an annotated tag, which `git log` leaves
        # out. It ends in `:` because git appends "$@" to the command.
        # It also skips the commits that a remote named upstream holds: a fork branch
        # rebased on upstream carries them, and their test fixtures refused the push.
        # Not those of every remote: a private one can hold what must not go public,
        # and angerona does not look for secrets or work terms.
        # When the remote lacks a branch that its tracking refs hold, the refs can be from
        # an old address of that remote, so the hook does not use them. It cannot see a new
        # address when the pushed branch has no tracking ref.
        # first-parent shows all that a merge brought in, also from upstream. When it
        # finds something, remerge shows only what the merge itself changed. git skips
        # a merge of three or more branches in that mode, so first-parent decides there.
        # remerge comes second because it does each merge again, with its merge drivers.
        # When its git log fails, gitleaks scans nothing, prints the error and exits 0.
        # A clean run prints nothing at this log level, so any output refuses the push.
        gitleaks-push = {
          event = "pre-push";
          command = joinLines ''
            rules=default; [ -e ~/.config/git/config-work ] && rules=work; \
            not=; case $1 in ''' | *[[:space:]]* | *[][*?\\]*) ;; \
            *) git remote | grep -qxF -- "$1" && not=" --not --remotes=$1 --remotes=upstream" ;; esac; \
            ${terms} \
            scan() { commits="--root --diff-merges=$1 $sha$not"; \
            out=$(${gitleaks} git --log-level=error --no-banner --redact -v --ignore-gitleaks-allow -c ~/.config/gitleaks/"$rules".toml \
            --log-opts="--no-color --no-ext-diff --no-textconv $commits" 2>&1) && [ -z "$out" ] && \
            out=$(terms git log --format= -p $commits) && [ -z "$out" ]; }; \
            while read -r _ sha ref old; do \
            case $sha in *[!0]*) ;; *) continue ;; esac; \
            git rev-parse -q --verify "$sha^{commit}" >/dev/null || \
            { echo "gitleaks-push: $sha is not a commit, and gitleaks scans only commits" >&2; exit 1; }; \
            case $old in *[!0]*) ref= ;; \
            *) git show-ref -q --verify "refs/remotes/$1/''${ref#refs/heads/}" && not=" --not --remotes=upstream" ;; esac; \
            scan first-parent || \
            { [ "$(git rev-list --min-parents=3 --count $sha$not)" = 0 ] && scan remerge; } || \
            { printf '%s\n' "$out" >&2; exit 1; }; \
            msgs=$(git show -s --no-show-signature --format= "$sha" && echo && git log --no-show-signature --format=raw $sha$not | sed -E '/^(commit|tree|parent) /d') || exit 1; \
            printf '%s\n\n%s' "$ref" "$msgs" | ${gitleaks} stdin --no-banner --redact -v --ignore-gitleaks-allow -c ~/.config/gitleaks/"$rules".toml || exit 1; \
            done; :'';
        };

        # The personal-details guard, angerona, in every repo: refuses a push that
        # names me (my emails on a public remote; my home path, login or machine name
        # anywhere). home-manager writes this block, and `angerona doctor` checks
        # the value. Without angerona on the hook's PATH (Xcode's, for one), a push
        # goes through unchecked, with a note.
        # `angerona setup` cannot write this block: the git config is a read-only
        # store file, and git locks it even to write an unchanged value. If doctor
        # says the hook changed, copy the new command from angerona into this block.
        angerona = {
          event = "pre-push";
          command = ''f() { if command -v angerona >/dev/null 2>&1; then angerona check-push "$@"; else echo 'angerona not found, push not checked: put it on the PATH git gives this hook' >&2; fi; }; f'';
        };
      };
    };

    ignores = [
      "**/.claude/settings.local.json"
      # Claude Code session buffer (may capture identities/paths) — never commit it
      ".remember/"
    ];

    includes = [
      # Per-machine identity (signing key, etc.). The private flake writes config-local.
      { path = "~/.config/git/config-local"; }
      # Conditional includes
      {
        condition = "gitdir:~/Developer/work/";
        path = "~/.config/git/config-work";
      }
    ];
  };
}
