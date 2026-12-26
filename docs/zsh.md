## Navigation
`Ctrl+A` - start of line; `Ctrl+E` - end of line
`z <name>` - jump to a frequently visited directory; `zi` - pick one with fzf

## Editing
`Ctrl+U` - delete line; `Ctrl+K` - delete to end
`Ctrl+W` - delete previous word; `Alt+D` - delete next word
`Ctrl+Y` - yank deleted text; `Alt+T` - transpose words
`Ctrl+Q` - push line

## Globbing
`*.txt` - wildcard; `**/*.txt` - recursive
`file?.txt` - single character; `{a,b}` - alternation
Example: `mv *.{md,txt} docs/`

## History
`Alt+.` / `Esc+_` - last word; repeat for older history
`!!:s/x/y` - substitute; `^foo^bar` - replace and run
`fc` - edit history; `r` - repeat last command

## Custom
`gws` - switch worktrees with fzf by branch or path
`gnew <branch> [start-point]` - create a branch from HEAD or a given ref and enter its worktree. In `api`, `gnew feat/login` creates `~/w/api-feat-login`.
`gc` - preview cleanup candidates after `git fetch --prune`. Git may refuse to remove some worktrees.
`gc --apply` - remove linked worktrees and force-delete branches with gone upstreams, even if unmerged. Skips the current branch and keeps branches if worktree removal fails. Ignored files can be deleted.
`Ctrl+G` - edit current command in `$EDITOR`
`Ctrl+Shift+/` - show this cheatsheet
