# New laptop setup (Windows)

Everything on GitHub (repositories, rulesets, environments, secrets, merge queue) stays as it is. A new laptop only needs tools, a sign-in and clones.

## Quick way: two scripts (about 20 minutes)

1. **Download this repository**: open <https://github.com/rainpends-dev/.github>, click **Code > Download ZIP**, and extract it, for example to `Downloads\.github-main`.
2. **Part 1, tools.** Open PowerShell with **Run as administrator**, then:
   ```powershell
   cd $HOME\Downloads\.github-main
   powershell -ExecutionPolicy Bypass -File .\tools\setup-1-tools.ps1
   ```
   It installs Java 25, Git, the GitHub CLI, VS Code, Node.js and the Clojure CLI, sets `JAVA_HOME`, and adds the Calva extension. Click through the Clojure installer when it opens.
3. **Close every PowerShell window.**
4. **Part 2, account.** Open a **normal** PowerShell (not admin), then:
   ```powershell
   cd $HOME\Downloads\.github-main
   powershell -ExecutionPolicy Bypass -File .\tools\setup-2-account.ps1
   ```
   It signs you in to GitHub, sets your Git name and private no-reply email, clones the repositories into `~\code` (`.github` goes into `dot-github`), and loads the shortcuts.
5. **Open a new PowerShell** and run `ahelp`. You can delete the downloaded ZIP and folder.

Both scripts are safe to run again if something fails partway.

## Manual way

| Step | Run in | Command |
| --- | --- | --- |
| Tools | Admin | `winget install --id <id> -e` for `EclipseAdoptium.Temurin.25.JDK`, `Git.Git`, `GitHub.cli`, `Microsoft.VisualStudioCode`, `OpenJS.NodeJS.LTS` |
| JAVA_HOME | Admin (new window) | `[Environment]::SetEnvironmentVariable("JAVA_HOME", (Split-Path (Split-Path (Get-Command java).Source)), "Machine")` |
| Clojure CLI | Admin | Install the latest `.msi` from <https://github.com/casselc/clj-msi/releases> |
| Calva | Normal | `code --install-extension betterthantomorrow.calva` |
| Sign in | Normal | `gh auth login`, `gh auth setup-git`, `gh extension install github/gh-stack` |
| Git identity | Normal | `git config --global user.name "Rainier Pendon"` and `git config --global user.email "125429209+rainpends@users.noreply.github.com"` |
| Clone | Normal | `gh repo clone rainpends-dev/.github $HOME\code\dot-github`, then each project into `$HOME\code` |
| Shortcuts | Normal | See "Setting up the shortcuts" in [CONTRIBUTING.md](CONTRIBUTING.md) |

## Check it works

```powershell
cd $HOME\code\donations-api
clojure -X:test          # should end with "0 failures, 0 errors"
ahelp                    # lists the shortcuts
```

## Common problems

| Problem | Fix |
| --- | --- |
| `Requested registry access is not allowed` | That step needs an **administrator** PowerShell. |
| `Java is Required` from the Clojure installer | Set `JAVA_HOME` first (part 1 does it), then rerun the installer from a new admin window. Pressing OK and continuing usually works too. |
| `... is not digitally signed` when loading `arc.ps1` | The file came from a downloaded ZIP. Run `Get-ChildItem $HOME\code\dot-github -Recurse \| Unblock-File`, then `. $PROFILE`. |
| `winget` not recognized | Update **App Installer** from the Microsoft Store, or run Windows Update. |
| `unable to find git executable` after `gh auth login` | Install Git, open a new window, then run `gh auth setup-git`. |

## Things that live on GitHub, not the laptop

- **`CHATOPS_TOKEN`** is an organization secret. It expires after 90 days: create a new fine-grained token (resource owner `rainpends-dev`, all repositories; Contents, Pull requests, Issues and Actions read/write), then run `gh auth refresh -s admin:org` and `gh secret set CHATOPS_TOKEN --org rainpends-dev --visibility all`.
- **Rulesets, environments and auto-merge** are per repository. See the checklist in each template's README.
