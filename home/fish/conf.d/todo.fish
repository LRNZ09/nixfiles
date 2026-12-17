# Open follow-ups from every Backlog.md board, shown in every new interactive
# shell: the home board in ~/backlog and each repo board at
# ~/Developer/<owner>/<repo>/backlog, found at each start. The board of the
# folder the shell starts in shows its whole list: a repo's board inside that
# repo, the home board anywhere else under ~. Every other board shows only its
# count. Claude Code sessions read their folder's board through the backlog
# MCP server instead.
status is-interactive; or return

function __todo_board --argument-names label root here
    test -d $root/backlog/tasks; or return
    set -l open (sh -c 'cd "$1" && exec backlog task list --plain --exclude-status Done' sh $root 2>/dev/null | string match -r '^\s+(?:\[[A-Z]+\] )?[A-Za-z]+-[0-9]+(?:\.[0-9]+)* .*')
    test (count $open) -gt 0; or return
    if test "$root" = "$here"
        echo "$label follow-ups: "(count $open)
        printf '%s\n' $open
    else
        echo "$label follow-ups: "(count $open)" (cd "(string replace -- $HOME '~' $root)", then: backlog board)"
    end
end

function fish_greeting
    command -q backlog; or return
    set -l repos
    for tasks in $HOME/Developer/*/*/backlog/tasks
        set -a repos (string replace -r -- '/backlog/tasks$' '' $tasks)
    end
    # The start folder's board is the deepest board folder that holds $PWD. Repo
    # boards sit below the home board and never inside each other, so the last match wins.
    set -l here
    for root in $HOME $repos
        if string match -q -- $root $PWD; or string match -q -- "$root/*" $PWD
            set here $root
        end
    end
    __todo_board Home $HOME "$here"
    for repo in $repos
        __todo_board (path basename -- $repo) $repo "$here"
    end
end
