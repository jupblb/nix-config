## Communication

Use plain language. Explain why a change matters and any real risks, rather than giving a file-by-file summary. Do not refer to anything only by an ID, acronym, count or shorthand, such as a decision number, a standard's section or "the nine issues"; say in a few words what it is when you first mention it in a reply.

## Worktrees

Create worktrees with `git wt <branch> <start-point>` and work in them with absolute paths. Prefer it over the EnterWorktree tool, which fails on bare repositories and confines the session to the new worktree.

## Researching OSS repo

You may clone OSS repositories to `/tmp` when you need to understand their contents. Just remove the clone once you are done. Always clone with `--depth=1`.
