# .github

Shared settings for every repository in this organization:

- `profile/README.md`: the organization's front page
- `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/`: default templates
- `.github/workflows/chatops.yml`: `/land` and `/deploy` commands
- `.github/workflows/deploy.yml`: staging, then production after approval
- `.github/workflows/pr-title.yml`: checks pull request titles
- `CONTRIBUTING.md`: how we work (tickets, commits, draft, update, land)
- `tools/arc.ps1`: Phabricator-style shortcuts (`astart`, `adiff`, `aupdate`, `aready`, `aland`)
