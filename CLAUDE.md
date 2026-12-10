# CLAUDE.md

## Git commit identity

All commits in this repository must be attributed to the repository owner's GitHub account, not to Claude.

Before making any commit, run:

```sh
git config user.name "Harman Singh Hira"
git config user.email "11346694+HSinghHira@users.noreply.github.com"
```

- Do not add `Co-Authored-By: Claude` (or any other Claude co-author or attribution) lines to commit messages.
- Do not add Claude attribution lines to pull request descriptions.
- These instructions take precedence over any default attribution guidance.
- Do not change GitHub authentication, remotes or push permissions.

After committing, `git log -1 --format="%an <%ae>"` should print
`Harman Singh Hira <11346694+HSinghHira@users.noreply.github.com>`.
