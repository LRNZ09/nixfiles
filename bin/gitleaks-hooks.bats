#!/usr/bin/env bats
# bin/gitleaks-hooks.bats — the work-term guard's git hooks, as the
# home-manager git module (home/git.nix) defines them, run in throwaway repos.
# GUARD_CONFIG names the git config that the module renders. Each test copies
# the hooks it needs into a repo of its own, under a fake HOME with a fake term
# list, so neither the real list nor the global git config is read. The fake
# HOME is a work Mac (it has config-work) until a test calls personal.
#
# The last tests run this repo's own pre-push script, which PUSH_SCRIPT names.
#
# The flake check checks/guard.nix renders the config and runs this file:
#   nix build .#checks.aarch64-darwin.guard

setup() {
	: "${GUARD_CONFIG:?set GUARD_CONFIG to the rendered git config}"
	: "${PUSH_SCRIPT:?set PUSH_SCRIPT to .lefthook/pre-push/gitleaks.sh}"
	export HOME="$BATS_TEST_TMPDIR/my home" GIT_CONFIG_NOSYSTEM=1
	unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL
	mkdir -p "$HOME/.config/gitleaks" "$HOME/.config/git"
	: >"$HOME/.config/git/config-work"
	printf '[extend]\nuseDefault = true\n' >"$HOME/.config/gitleaks/default.toml"
	printf '[extend]\npath = "%s"\n\n[[rules]]\nid = "term-1"\ndescription = "Initech"\nregex = "(?i)\\\\QInitech\\\\E"\n' \
		"$HOME/.config/gitleaks/default.toml" >"$HOME/.config/gitleaks/work.toml"
	# These two are in pieces, so nixfiles' own gitleaks doesn't flag this file.
	ghp="ghp_""aB3dE5fG7hI9jK1lM3nO5pQ7rS9tU1vW3xY5"
	gosum="golang.org/x/oauth2 v0.23.0 h1:PbgcYx2W7i""4LvjJWEbf0ngHV6qJYr86PkAV3bXdLEbs="

	git init -q --bare "$BATS_TEST_TMPDIR/remote.git"
	git init -q -b main "$BATS_TEST_TMPDIR/work"
	cd "$BATS_TEST_TMPDIR/work"
	git config user.name Test
	git config user.email test@users.noreply.github.com
	git config commit.gpgsign false
	git config tag.gpgsign false
	git remote add origin ../remote.git
	commit clean hello
	git push -q origin main
}

# Copies hook $1's event and command from GUARD_CONFIG into this repo.
hook() {
	git config "hook.$1.event" "$(git config --file "$GUARD_CONFIG" "hook.$1.event")"
	git config "hook.$1.command" "$(git config --file "$GUARD_CONFIG" "hook.$1.command")"
}

# Makes PUSH_SCRIPT this repo's pre-push hook, with gitleaks' built-in rules.
repo_script() {
	cp "$HOME/.config/gitleaks/default.toml" .gitleaks.toml
	git config hook.script.event pre-push
	git config hook.script.command "sh $PUSH_SCRIPT"
}

# Commits a file $1 holding the line $2.
commit() {
	printf '%s\n' "$2" >"$1"
	git add "$1"
	git commit -qm "add $1"
}

# Adds a remote $1 that holds a commit naming a term, which origin lacks.
only_on() {
	git init -q --bare "$BATS_TEST_TMPDIR/$1.git"
	git remote add "$1" "../$1.git"
	commit f Initech
	git push -q "$1" HEAD:main
}

# Makes the fake HOME a personal Mac: no config-work, no work.toml.
personal() {
	rm "$HOME/.config/git/config-work" "$HOME/.config/gitleaks/work.toml"
}

@test "msg refuses a message naming a term" {
	hook gitleaks-msg
	echo x >f
	git add f
	run git commit -qm "fix for INITECH"
	[ "$status" -ne 0 ]
}

@test "msg passes a clean message" {
	hook gitleaks-msg
	echo x >f
	git add f
	run git commit -qm "fix typo"
	[ "$status" -eq 0 ]
}

@test "staged refuses a term inside a longer word" {
	hook gitleaks-staged
	run commit f myinitechapp
	[ "$status" -ne 0 ]
}

@test "staged refuses a secret" {
	hook gitleaks-staged
	run commit f "$ghp"
	[ "$status" -ne 0 ]
}

@test "staged passes a clean change" {
	hook gitleaks-staged
	run commit f hello
	[ "$status" -eq 0 ]
}

# macOS' own tr stops at such bytes, unless the hook sets its locale.
@test "staged passes a clean image" {
	hook gitleaks-staged
	export LC_ALL=en_US.UTF-8
	printf '\211PNG\377\0\376' >logo.png
	git add logo.png
	run git commit -qm "add a logo"
	[ "$status" -eq 0 ]
}

@test "staged refuses a secret that only the file's path gives away" {
	hook gitleaks-staged
	run commit nuget.config '<add key="ClearTextPassword" value="33fL8qloppa" />'
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in a lock file" {
	hook gitleaks-staged
	run commit package-lock.json Initech
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in an SVG" {
	hook gitleaks-staged
	run commit logo.svg Initech
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in the name of an empty file" {
	hook gitleaks-staged
	: >Initech
	git add Initech
	run git commit -qm "add a file"
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in the new name of a file" {
	commit f hello
	hook gitleaks-staged
	git mv f Initech
	run git commit -qm "rename a file"
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in the name of a copy" {
	commit f hello
	hook gitleaks-staged
	git config diff.renames copies
	cp f Initech
	echo more >>f
	git add f Initech
	run git commit -qm "copy a file"
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in a file marked -diff" {
	hook gitleaks-staged
	echo '* -diff' >.git/info/attributes
	run commit f Initech
	[ "$status" -ne 0 ]
}

@test "staged refuses a term in UTF-16" {
	hook gitleaks-staged
	printf 'I\0n\0i\0t\0e\0c\0h\0' >f
	git add f
	run git commit -qm "add f"
	[ "$status" -ne 0 ]
}

@test "staged refuses a term with color.ui always" {
	hook gitleaks-staged
	git config color.ui always
	run commit f Initech
	[ "$status" -ne 0 ]
}

@test "staged refuses a term a textconv driver would hide" {
	hook gitleaks-staged
	echo '* diff=blank' >.git/info/attributes
	git config diff.blank.textconv true
	run commit f Initech
	[ "$status" -ne 0 ]
}

@test "staged refuses a term an external diff would hide" {
	hook gitleaks-staged
	git config diff.external true
	run commit package-lock.json Initech
	[ "$status" -ne 0 ]
}

# gitleaks reads a long change in pieces. The term fills each line, so a cut that is
# not between two lines loses one.
@test "staged finds every term in a long change" {
	hook gitleaks-staged
	printf '[extend]\nuseDefault = true\n\n[[rules]]\nid = "long-term"\nregex = "Initech0{60}"\n' >"$HOME/.config/gitleaks/work.toml"
	yes "$(printf 'Initech%060d' 0)" | head -n 5000 >package-lock.json
	git add package-lock.json
	run git commit -qm "add a lock file"
	[ "$(grep -c long-term <<<"$output")" -eq 5000 ]
}

@test "staged refuses when git cannot make the diff" {
	hook gitleaks-staged
	echo '* diff=bad' >.git/info/attributes
	git config diff.bad.xfuncname '('
	run commit f hello
	[ "$status" -ne 0 ]
}

@test "staged says where to look when it names no file" {
	hook gitleaks-staged
	run commit package-lock.json Initech
	[[ $output == *"lock files"* ]]
}

@test "staged passes the removal of a term" {
	commit package-lock.json Initech
	hook gitleaks-staged
	run commit package-lock.json hello
	[ "$status" -eq 0 ]
}

@test "staged passes the removal of a file named after a term" {
	commit Initech hello
	hook gitleaks-staged
	git rm -q Initech
	run git commit -qm "remove a file"
	[ "$status" -eq 0 ]
}

@test "staged passes a rename that drops a term" {
	commit Initech hello
	hook gitleaks-staged
	git mv Initech f
	run git commit -qm "rename a file"
	[ "$status" -eq 0 ]
}

@test "staged passes a move of a file that holds a term" {
	commit package-lock.json Initech
	hook gitleaks-staged
	mkdir app
	git mv package-lock.json app
	run git commit -qm "move a file"
	[ "$status" -eq 0 ]
}

# gitleaks skips lock files because its secret rules take such hashes for keys.
@test "staged passes a hash in a lock file that looks like a secret" {
	hook gitleaks-staged
	run commit go.sum "$gosum"
	[ "$status" -eq 0 ]
}

@test "staged passes a hash that looks like a secret on a personal Mac" {
	personal
	hook gitleaks-staged
	run commit go.sum "$gosum"
	[ "$status" -eq 0 ]
}

@test "staged passes an edit of a file whose folder is named after a term" {
	mkdir Initech
	commit Initech/f hello
	hook gitleaks-staged
	run commit Initech/f bye
	[ "$status" -eq 0 ]
}

@test "staged refuses a term after two plus signs" {
	hook gitleaks-staged
	run commit package-lock.json '++ Initech'
	[ "$status" -ne 0 ]
}

@test "staged refuses on a work Mac without work.toml" {
	hook gitleaks-staged
	rm "$HOME/.config/gitleaks/work.toml"
	run commit f hello
	[ "$status" -ne 0 ]
}

@test "msg refuses on a work Mac without work.toml" {
	hook gitleaks-msg
	rm "$HOME/.config/gitleaks/work.toml"
	echo x >f
	git add f
	run git commit -qm "fix typo"
	[ "$status" -ne 0 ]
}

@test "push refuses on a work Mac without work.toml" {
	hook gitleaks-push
	rm "$HOME/.config/gitleaks/work.toml"
	commit f hello
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "msg passes a term on a personal Mac" {
	personal
	hook gitleaks-msg
	echo x >f
	git add f
	run git commit -qm "fix for Initech"
	[ "$status" -eq 0 ]
}

@test "msg refuses a secret on a personal Mac" {
	personal
	hook gitleaks-msg
	echo x >f
	git add f
	run git commit -qm "token $ghp"
	[ "$status" -ne 0 ]
}

@test "staged passes a term on a personal Mac" {
	personal
	hook gitleaks-staged
	run commit f Initech
	[ "$status" -eq 0 ]
}

@test "staged refuses a secret on a personal Mac" {
	personal
	hook gitleaks-staged
	run commit f "$ghp"
	[ "$status" -ne 0 ]
}

@test "push passes a term on a personal Mac" {
	personal
	hook gitleaks-push
	commit f Initech
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push refuses a secret on a personal Mac" {
	personal
	hook gitleaks-push
	commit f "$ghp"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a commit naming a term" {
	hook gitleaks-push
	commit f Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in a lock file" {
	hook gitleaks-push
	commit package-lock.json Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in an SVG" {
	hook gitleaks-push
	commit logo.svg Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in the name of an empty file" {
	hook gitleaks-push
	: >Initech
	git add Initech
	git commit -qm "add a file"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in a file marked -diff" {
	hook gitleaks-push
	echo '* -diff' >.git/info/attributes
	commit f Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push says where to look when it names no file" {
	hook gitleaks-push
	commit package-lock.json Initech
	run git push -q origin HEAD:main
	[[ $output == *"lock files"* ]]
}

@test "push passes the removal of a term" {
	commit package-lock.json Initech
	git push -q origin main
	hook gitleaks-push
	commit package-lock.json hello
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push passes a move of a file that holds a term" {
	commit package-lock.json Initech
	git push -q origin main
	hook gitleaks-push
	mkdir app
	git mv package-lock.json app
	git commit -qm "move a file"
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push refuses a commit whose message names a term" {
	hook gitleaks-push
	echo x >f
	git add f
	git commit -qm "port the Initech fix"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a commit whose author names a term" {
	hook gitleaks-push
	git commit -q --allow-empty -m "fix typo" --author "Initech Bot <bot@users.noreply.github.com>"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a commit whose committer names a term" {
	hook gitleaks-push
	GIT_COMMITTER_NAME="Initech Bot" git commit -q --allow-empty -m "fix typo"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

# git copies a signed tag into the merge commit.
@test "push refuses a merge of a signed tag whose message names a term" {
	hook gitleaks-push
	git switch -q -c side
	commit s hello
	git tag -a -m "port the Initech fix" -m "-----BEGIN PGP SIGNATURE-----" v1
	git switch -q main
	commit m hello
	git merge -q --no-ff -m "merge v1" v1
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

# With this word near, gitleaks takes any commit hash for a key.
@test "push passes a message that names Sourcegraph" {
	hook gitleaks-push
	git commit -q --allow-empty -m "link the Sourcegraph docs"
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push refuses a new branch whose name holds a term" {
	hook gitleaks-push
	run git push -q origin HEAD:refs/heads/fix/initech-login
	[ "$status" -ne 0 ]
}

@test "push refuses a new tag whose name holds a term" {
	hook gitleaks-push
	git tag initech-1.0
	run git push -q origin initech-1.0
	[ "$status" -ne 0 ]
}

@test "push passes a branch name that the remote holds" {
	git push -q origin HEAD:refs/heads/initech
	hook gitleaks-push
	commit f hello
	run git push -q origin HEAD:refs/heads/initech
	[ "$status" -eq 0 ]
}

@test "push passes the deletion of a branch named after a term" {
	git push -q origin HEAD:refs/heads/initech
	hook gitleaks-push
	run git push -q origin :refs/heads/initech
	[ "$status" -eq 0 ]
}

@test "push refuses a tag whose message names a term" {
	hook gitleaks-push
	git tag -am "port the Initech fix" v1
	run git push -q origin v1
	[ "$status" -ne 0 ]
}

@test "push refuses a followed tag whose message holds a secret" {
	hook gitleaks-push
	git config push.followTags true
	commit f hello
	git tag -am "token $ghp" v1
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push passes a clean tag" {
	hook gitleaks-push
	git tag -am "first release" v1
	run git push -q origin v1
	[ "$status" -eq 0 ]
}

@test "push does not join a tag message to a commit message" {
	hook gitleaks-push
	git commit -q --allow-empty -m "tech debt"
	printf 'first Ini' | git tag -a --cleanup=verbatim -F - v1
	run git push -q origin v1
	[ "$status" -eq 0 ]
}

@test "push passes a clean commit" {
	hook gitleaks-push
	commit f hello
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push skips what the remote holds" {
	commit f Initech
	git push -q origin main
	hook gitleaks-push
	commit g hello
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push skips what upstream holds" {
	only_on upstream
	hook gitleaks-push
	commit g hello
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push scans the old commits when the remote has a new address" {
	commit f Initech
	git push -q origin main
	git init -q --bare ../new.git
	git remote set-url origin ../new.git
	hook gitleaks-push
	run git push -q origin main
	[ "$status" -ne 0 ]
}

@test "push of a branch that the remote deleted skips what upstream holds" {
	only_on upstream
	git push -q origin HEAD:refs/heads/side
	git --git-dir=../remote.git update-ref -d refs/heads/side
	hook gitleaks-push
	commit g hello
	run git push -q origin HEAD:refs/heads/side
	[ "$status" -eq 0 ]
}

@test "push refuses a term that only another remote holds" {
	only_on private
	hook gitleaks-push
	commit g hello
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term with color.ui always" {
	hook gitleaks-push
	git config color.ui always
	commit f Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term a textconv driver would hide" {
	hook gitleaks-push
	echo '* diff=blank' >.git/info/attributes
	git config diff.blank.textconv true
	commit f Initech
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in a root commit with log.showRoot off" {
	hook gitleaks-push
	git config log.showRoot false
	git switch -q --orphan other
	commit f Initech
	run git push -q origin other
	[ "$status" -ne 0 ]
}

@test "push refuses a term only a merge adds" {
	hook gitleaks-push
	git switch -q -c side
	commit s hello
	git switch -q main
	commit m hello
	git merge -q --no-commit side
	printf 'Initech\n' >f
	git add f
	git commit -qm merge
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term only a merge of three branches adds" {
	hook gitleaks-push
	git switch -q -c side1
	commit s1 hello
	git switch -q -c side2 main
	commit s2 hello
	git switch -q main
	commit m hello
	git merge -q --no-commit side1 side2
	printf 'Initech\n' >f
	git add f
	git commit -qm merge
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term only a conflict resolution adds" {
	hook gitleaks-push
	git switch -q -c side
	commit c left
	git switch -q main
	commit c right
	run git merge -q side
	printf 'Initech\n' >c
	git add c
	git commit -qm merge
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in a lock file only a conflict resolution adds" {
	hook gitleaks-push
	git switch -q -c side
	commit package-lock.json left
	git switch -q main
	commit package-lock.json right
	run git merge -q side
	printf 'Initech\n' >package-lock.json
	git add package-lock.json
	git commit -qm merge
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push skips what a merge of upstream brings in" {
	git switch -q -c side
	only_on upstream
	git switch -q main
	commit g hello
	git merge -q --no-edit side
	hook gitleaks-push
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push skips a lock file that a merge of upstream brings in" {
	git init -q --bare "$BATS_TEST_TMPDIR/upstream.git"
	git remote add upstream ../upstream.git
	git switch -q -c side
	commit package-lock.json Initech
	git push -q upstream HEAD:main
	git switch -q main
	commit g hello
	git merge -q --no-edit side
	hook gitleaks-push
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push passes a merge that keeps a line the remote holds" {
	commit f Initech
	git push -q origin main
	git switch -q -c side
	commit f hello
	git switch -q main
	git merge -q --no-edit -s ours side
	hook gitleaks-push
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "push refuses when gitleaks cannot read the changes" {
	hook gitleaks-push
	commit f hello
	echo '* diff=bad' >.git/info/attributes
	git config diff.bad.xfuncname '('
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses when a step of the text scan fails" {
	hook gitleaks-push
	commit f hello
	mkdir "$HOME/bin"
	ln -s "$(type -P false)" "$HOME/bin/awk"
	export PATH="$HOME/bin:$PATH"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a term in a commit whose signature git cannot check" {
	hook gitleaks-push
	commit f Initech
	signed=$(git cat-file commit HEAD | awk '!s && !$0 { print "gpgsig x"; s = 1 } 1' | git hash-object -t commit -w --stdin)
	git config log.showSignature true
	git config gpg.program no-such-gpg
	run git push -q origin "$signed:main"
	[ "$status" -ne 0 ]
}

@test "push to a remote named * scans every commit" {
	commit f Initech
	git push -q origin main
	git config 'remote.*.url' ../remote.git
	hook gitleaks-push
	commit g hello
	run git push -q '*' HEAD:main
	[ "$status" -ne 0 ]
}

@test "push refuses a ref that is not a commit" {
	hook gitleaks-push
	git tag blobtag "$(echo x | git hash-object -w --stdin)"
	run git push -q origin blobtag
	[ "$status" -ne 0 ]
}

@test "push passes a deletion" {
	git push -q origin HEAD:refs/heads/old
	hook gitleaks-push
	run git push -q origin :refs/heads/old
	[ "$status" -eq 0 ]
}

@test "repo script passes a clean commit" {
	repo_script
	commit f hello
	run git push -q origin HEAD:main
	[ "$status" -eq 0 ]
}

@test "repo script refuses a secret and shows the finding" {
	repo_script
	commit f "$ghp"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ] && [[ $output == *github-pat* ]]
}

@test "repo script refuses a secret in a file marked -diff" {
	repo_script
	echo '* -diff' >.git/info/attributes
	commit f "$ghp"
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "repo script refuses when gitleaks cannot read the changes" {
	repo_script
	commit f hello
	echo '* diff=bad' >.git/info/attributes
	git config diff.bad.xfuncname '('
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ]
}

@test "repo script refuses a secret in a commit whose signature git cannot check" {
	repo_script
	commit f "$ghp"
	signed=$(git cat-file commit HEAD | awk '!s && !$0 { print "gpgsig x"; s = 1 } 1' | git hash-object -t commit -w --stdin)
	git config log.showSignature true
	git config gpg.program no-such-gpg
	run git push -q origin "$signed:main"
	[ "$status" -ne 0 ]
}

@test "repo script refuses without its rules file and says so" {
	repo_script
	rm .gitleaks.toml
	commit f hello
	run git push -q origin HEAD:main
	[ "$status" -ne 0 ] && [[ $output == *gitleaks.toml* ]]
}
