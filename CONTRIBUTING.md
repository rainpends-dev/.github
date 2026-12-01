# How we work

These guidelines apply to every repository in rainpends-dev.

## 1. Start from a ticket

Every change starts as an issue. One issue = one pull request.

Write the issue with a clear goal and a "Done when" line, so you know when it's finished.

## 2. Branch off `main`

```
astart 12          # = git switch main; git pull; gh issue develop 12 --checkout
```

`gh issue develop` names the branch after the issue (for example `12-add-health-endpoint`) and links it to the issue.

## 3. One commit per change

Keep each pull request to a single commit. Write the message as:

```
type(scope): summary in the imperative, lowercase
```

| Type | Use for |
| --- | --- |
| `feat` | A new feature |
| `fix` | A bug fix |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `test` | Adding or fixing tests |
| `docs` | Documentation only |
| `ci` | Workflows and pipeline |
| `build` | Dependencies and build setup |
| `chore` | Anything else (tooling, cleanup) |

The scope is the area of the code, like the repo tags in Phabricator (`rGAF`, `rAPI`, `rTS`):

| Scope | Area |
| --- | --- |
| `api` | HTTP handlers and routes |
| `db` | Database, queries, migrations |
| `core` | Pure business logic |
| `ui` | Front end |
| `ci` | Workflows |

Examples:

```
feat(api): add GET /health
fix(db): use unqualified keys in donation queries
test(core): cover summary with an empty list
ci: run tests on merge_group
```

Add `!` after the type for breaking changes: `feat(api)!: rename /donations to /gifts`.

## 4. Open a draft pull request

```
adiff              # = push the branch and open a draft PR with "Closes #<issue>"
```

The pull request title is checked against the format above. It becomes the commit message on `main`.

## 5. Update it

Amend the same commit and force-push:

```
git add .
aupdate            # = git commit --amend --no-edit; git push --force-with-lease
```

Force-pushing your own branch is fine. Force-pushing `main` is blocked.

## 6. Review, then land

1. Review your own diff on GitHub as if someone else wrote it.
2. `aready` to mark the pull request ready.
3. When the `test` check is green, `aland` (or comment `/land`). The merge queue tests it again and squashes it onto `main`.
4. `deploy` ships it to staging, then waits for your approval for production.

## Stacked changes

For work that needs several dependent pull requests, use `gh stack` so each layer can be reviewed and landed in order.

## Setting up the shortcuts

The `astart`, `adiff`, `aupdate`, `aready` and `aland` commands live in `tools/arc.ps1` in this repository. Load them in every PowerShell window by adding this line to your profile (`notepad $PROFILE`):

```
. "$HOME\code\dot-github\tools\arc.ps1"
```
