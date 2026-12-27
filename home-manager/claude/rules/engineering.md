## Scope

Prefer the smallest correct diff. Avoid unrelated cleanup and unnecessary abstractions.

## Comments

This covers all prose you add: comments, docstrings, comments in config files, description and help strings, and docs.

Write none unless a reader who knows the language and its libraries would otherwise misread the code or break it in a later edit, and no name, type, test or error message already says it. For example:

- an upstream bug or quirk the code works around, with its issue or advisory ID;
- the security reason for a check, an omission or a setting;
- an ordering, locking or keep-in-sync constraint, naming the other place;
- a contract the types cannot show;
- why a line that looks removable must stay.

Keep each to one or two lines. Never write:

- docstrings or comments that restate a name, signature, type or the next line, including on exceptions, constants, helpers, tests, fixtures and fakes;
- comments on test cases or parametrize entries;
- the reason for the current change, the bug that prompted it or background the code does not depend on; put those in the commit message or MR description;
- a fact already stated in an error message, another comment or AGENTS.md;
- references to history or time, such as `now`, `yet`, `previously` or `no longer`.

Docstrings the program consumes, such as tool descriptions and CLI help, follow the same bar. When a change makes an existing comment wrong, fix it; leave other existing comments alone.

Before each commit, including commits that address review comments, read every added line of the staged diff and delete each comment that fails these rules. Subagents load these rules; do not paraphrase them in their briefs.

## AGENTS.md

Record only what an agent would get wrong from reading the code: invariants, hazards, cross-repo and deployment facts. Leave out what the code, a code comment or grep already shows, such as config keys, helper names, paths and MR numbers. When a change makes an AGENTS.md wrong, fix it in the same commit by editing existing lines rather than appending.

## Tests

1.  Do not write trivial tests.
2.  Do not test private functions, methods, classes, etc.
