# Phabricator-style shortcuts for the GitHub workflow in CONTRIBUTING.md.
# Load from your PowerShell profile:  . "$HOME\code\dot-github\tools\arc.ps1"

function astart([int]$Issue) {
  # Branch off the latest main, linked to the issue.
  git switch main
  git pull
  gh issue develop $Issue --checkout
}

function adiff {
  # Push the branch and open a draft pull request (like arc diff --draft).
  git push -u origin HEAD
  $title = git log -1 --format=%s
  $branch = git branch --show-current
  if ($branch -match '^(\d+)-') {
    gh pr create --draft --title $title --body "Closes #$($Matches[1])"
  } else {
    gh pr create --draft --fill
  }
}

function aupdate {
  # Amend the commit and update the pull request (like arc diff --update).
  git commit --amend --no-edit
  git push --force-with-lease
}

function aready {
  # Mark the draft pull request ready.
  gh pr ready
}

function aland {
  # Send the pull request to the merge queue (like arc land).
  gh pr comment --body "/land"
}
