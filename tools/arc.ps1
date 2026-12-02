# Phabricator-style shortcuts for the GitHub workflow in CONTRIBUTING.md.
# Load from your PowerShell profile:  . "$HOME\code\dot-github\tools\arc.ps1"
# They work in public and private repositories (private ones on the Free plan
# have no draft pull requests and no merge queue, so those steps adapt).

function Test-PublicRepo {
  (gh repo view --json visibility --jq .visibility) -eq 'PUBLIC'
}

function astart([int]$Issue) {
  # Branch off the latest main, linked to the issue.
  git switch main
  git pull
  gh issue develop $Issue --checkout
}

function adiff {
  # Push the branch and open a pull request (like arc diff).
  git push -u origin HEAD
  $title = git log -1 --format=%s
  $body = ''
  if ((git branch --show-current) -match '^(\d+)-') { $body = "Closes #$($Matches[1])" }
  $prArgs = @('pr', 'create', '--title', $title, '--body', $body)
  if (Test-PublicRepo) { $prArgs += '--draft' }
  gh @prArgs
}

function aupdate {
  # Amend the commit and update the pull request (like arc diff --update).
  git commit --amend --no-edit
  git push --force-with-lease
}

function apatch([int]$PullRequest) {
  # Check out someone's pull request locally (like arc patch).
  gh pr checkout $PullRequest
}

function alint {
  # Run the project's linter (like arc lint).
  if (Test-Path deps.edn) {
    if (Select-String -Path deps.edn -Pattern ':lint' -SimpleMatch -Quiet) { clojure -M:lint }
    else { Write-Host 'No :lint alias in deps.edn yet. See CONTRIBUTING.md.' }
  } elseif (Test-Path package.json) {
    $pkg = Get-Content package.json -Raw | ConvertFrom-Json
    if ($pkg.scripts.lint) { npm run lint }
    elseif ($pkg.scripts.typecheck) { npm run typecheck }
    else { Write-Host 'No lint or typecheck script in package.json.' }
  } else {
    Write-Host 'No deps.edn or package.json here, so nothing to lint.'
  }
}

function aready {
  # Mark the draft pull request ready (public repositories only).
  if (Test-PublicRepo) { gh pr ready }
  else { Write-Host 'Private repository: pull requests are not drafts, nothing to do.' }
}

function aland {
  # Land the pull request (like arc land).
  if (Test-PublicRepo) {
    gh pr comment --body '/land'
    Write-Host 'Sent /land. The merge queue will test and merge it.'
    return
  }
  $checks = gh pr checks 2>&1 | Out-String
  if ($checks -notmatch 'no checks reported') {
    gh pr checks --watch --fail-fast
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Checks failed, so not merging.'; return }
  }
  gh pr merge --squash --delete-branch
  git switch main
  git pull
}

function ahelp {
  Write-Host @'
astart <issue>   branch off main, linked to the issue
adiff            push and open a pull request (draft if public)
aupdate          amend the commit and update the pull request
apatch <pr>      check out a pull request locally
alint            run the project's linter
aready           mark the draft ready (public only)
aland            land it: /land if public, wait for checks and merge if private
'@
}
