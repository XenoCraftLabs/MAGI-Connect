<#
.SYNOPSIS
  Build, try and publish the MAGI Claude plugin.

.DESCRIPTION
  claude-test/ (magensec-test, MagenSec Test) is the working copy. claude/ (magensec, production)
  is produced from it by `promote`. The Claude directory installs claude/ from main on GitHub;
  nothing in dist/ is published. See DEVELOPING.md.

    ./build.ps1              same as ./build.ps1 build
    ./build.ps1 build        bump the dev build number, validate, install magensec-test in Claude
                             Code from this folder and pack dist/magensec-test.zip (for trying
                             the plugin in claude.ai chat: Plugins > Add > Upload plugin)
    ./build.ps1 install      install or refresh magensec-test in Claude Code only
    ./build.ps1 pack [prod]  zip claude-test/ (or claude/) into dist/, for manual upload tests only
    ./build.ps1 promote      write claude/ from claude-test/, check and validate it
    ./build.ps1 publish      promote, then commit, tag magensec--v<version> and push main;
                             claude-test/ moves on to the next patch version. Asks first unless -Yes.
    ./build.ps1 deploy       deploy the MagenSec server to Test, check its health and commit
                             "Record test release" in the MagenSec repo
    ./build.ps1 deploy prod  promote the release on Test to Prod (asks first unless -Yes), check
                             its health and commit "Record prod release"
    ./build.ps1 release      the whole production release: deploy prod, then publish. Asks once.
    ./build.ps1 check        fail if claude/ was edited by hand
    ./build.ps1 reset        rebuild claude-test/ from claude/ (drops unpromoted changes)
    ./build.ps1 status       versions, installed plugins and MCP servers

  Every run is logged to logs/<time>-<command>.log. Set CLAUDE_CLI to choose the Claude Code binary
  and MAGENSEC_REPO to the MagenSec checkout (default: the MagenSec folder next to this one).
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)]
  [ValidateSet('build', 'install', 'pack', 'promote', 'publish', 'deploy', 'release', 'check', 'reset', 'status', 'help')]
  [string]$Command = 'build',
  [Parameter(Position = 1)]
  [ValidateSet('test', 'prod')]
  [string]$Target = 'test',
  [switch]$Yes
)

$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Marketplace = 'magensec'
$Plugins = @{
  test = @{ Dir = 'claude-test'; Name = 'magensec-test' }
  prod = @{ Dir = 'claude'; Name = 'magensec' }
}

function Write-Step([string]$Text) { Write-Host "`n== $Text" -ForegroundColor Cyan }

function Invoke-Native([string]$Exe, [string[]]$Arguments, [switch]$AllowFail, [switch]$Quiet) {
  $output = & $Exe @Arguments 2>&1 | ForEach-Object { "$_" }
  $code = $LASTEXITCODE
  # -Quiet keeps expected failures (such as removing a plugin that is not installed) out of the console.
  if (-not ($Quiet -and $code -ne 0)) { $output | ForEach-Object { Write-Host "   $_" } }
  if ($code -ne 0 -and -not $AllowFail) { throw "$(Split-Path $Exe -Leaf) $($Arguments -join ' ') failed (exit $code)." }
  return ($output -join "`n")
}

function Invoke-Engine([string[]]$Arguments) { Invoke-Native 'node' (@("$Root/scripts/plugin.mjs") + $Arguments) }

# The desktop app's claude.exe (under WindowsApps) opens a window; the Claude Code CLI is a
# separate binary the app keeps under %LOCALAPPDATA%\Claude-Data\<package>\claude-code\<version>.
function Find-Claude {
  if ($env:CLAUDE_CLI) { return $env:CLAUDE_CLI }
  $onPath = Get-Command claude -CommandType Application -All -ErrorAction SilentlyContinue |
    Where-Object { $_.Source -notmatch 'WindowsApps' } | Select-Object -First 1
  if ($onPath) { return $onPath.Source }
  if ($env:LOCALAPPDATA) {
    $bundled = Get-ChildItem "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe" -ErrorAction SilentlyContinue |
      Sort-Object { [version]($_.Directory.Parent.Name -replace '[^\d.]', '') } -Descending | Select-Object -First 1
    if ($bundled) { return $bundled.FullName }
  }
  $local = Join-Path $HOME '.local/bin/claude.exe'
  if (Test-Path $local) { return $local }
  throw 'Claude Code was not found. Install it, or set CLAUDE_CLI to the claude binary.'
}

function Test-Plugin([string]$Claude, [string]$Path) {
  Write-Step "Validate $Path"
  Invoke-Native $Claude @('plugin', 'validate', (Join-Path $Root $Path)) | Out-Null
}

function Install-TestPlugin([string]$Claude) {
  Write-Step 'Install magensec-test in Claude Code from this folder'
  # The marketplace must be this folder, not the GitHub copy, so local edits are what gets installed.
  $listed = Invoke-Native $Claude @('plugin', 'marketplace', 'list', '--json')
  $json = $listed.Substring([Math]::Max(0, $listed.IndexOf('[')))
  $entry = @($json | ConvertFrom-Json) | Where-Object { $_.name -eq $Marketplace } | Select-Object -First 1
  $isHere = $entry -and (($entry | ConvertTo-Json -Depth 5 -Compress) -replace '\\\\', '\' -like "*$Root*")
  if ($entry -and -not $isHere) {
    Write-Host "   Marketplace '$Marketplace' points elsewhere; replacing it with $Root for development."
    Invoke-Native $Claude @('plugin', 'marketplace', 'remove', $Marketplace) | Out-Null
  }
  if ($isHere) { Invoke-Native $Claude @('plugin', 'marketplace', 'update', $Marketplace) | Out-Null }
  else { Invoke-Native $Claude @('plugin', 'marketplace', 'add', $Root) | Out-Null }
  # Reinstall rather than update, so the copy Claude Code holds is always this folder as it is now.
  # magi-test was the plugin's name before 0.3.0; remove it so two copies do not compete.
  foreach ($old in "magi-test@$Marketplace", "magensec-test@$Marketplace") {
    Invoke-Native $Claude @('plugin', 'uninstall', $old, '--keep-data') -AllowFail -Quiet | Out-Null
  }
  Invoke-Native $Claude @('plugin', 'install', "magensec-test@$Marketplace") | Out-Null
}

function New-Bundle([string]$Which) {
  $plugin = $Plugins[$Which]
  Write-Step "Pack $($plugin.Dir)/"
  $dist = Join-Path $Root 'dist'
  New-Item -ItemType Directory -Force $dist | Out-Null
  $zip = Join-Path $dist "$($plugin.Name).zip"
  Remove-Item $zip -Force -ErrorAction SilentlyContinue
  # Entries are named without a leading folder so .claude-plugin/plugin.json sits at the zip root.
  $entries = Get-ChildItem -Force (Join-Path $Root $plugin.Dir) | ForEach-Object Name
  Invoke-Native 'tar' (@('-a', '-c', '-f', $zip, '-C', (Join-Path $Root $plugin.Dir)) + $entries) | Out-Null
  Write-Host "   Wrote dist/$($plugin.Name).zip (not committed) for Plugins > Add > Upload plugin in claude.ai or the desktop app."
}

function Get-Version([string]$Dir) {
  (Get-Content -Raw (Join-Path $Root "$Dir/.claude-plugin/plugin.json") | ConvertFrom-Json).version
}

function Invoke-Promote([string]$Claude) {
  Write-Step 'Promote claude-test/ to claude/'
  Invoke-Engine @('promote') | Out-Null
  Invoke-Engine @('check') | Out-Null
  Test-Plugin $Claude 'claude'
  Test-Plugin $Claude '.'
  Write-Host '   Review with: git diff -- claude'
}

# The version claude/ will get: claude-test/'s without its -dev.N build number.
function Get-PublishVersion { (Get-Version 'claude-test') -replace '-dev\.\d+$', '' }

function Assert-PublishReady {
  $dirty = git -C $Root status --porcelain -- . ':!claude' ':!claude-test' ':!dist' ':!logs'
  if ($dirty) { throw "Commit or stash these first:`n$($dirty -join "`n")" }
  $tag = "magensec--v$(Get-PublishVersion)"
  if (git -C $Root tag --list $tag) { throw "Tag $tag already exists. Bump the version in claude-test/.claude-plugin/plugin.json." }
}

function Invoke-Publish([string]$Claude) {
  Assert-PublishReady
  Invoke-Promote $Claude
  $version = Get-Version 'claude'
  $tag = "magensec--v$version"
  Write-Step "Publish magensec $version"
  git -C $Root --no-pager diff --stat -- claude claude-test
  if (-not $Yes) {
    $answer = Read-Host "Commit, tag $tag and push main? This is what the Claude directory installs. [y/N]"
    if ($answer -notmatch '^(y|yes)$') { Write-Host '   Stopped; claude/ is promoted but nothing was committed.'; return }
  }
  $next = Invoke-Engine @('version', 'next')
  git -C $Root add -- claude claude-test .claude-plugin
  git -C $Root commit -q -m "Publish magensec $version" -m "claude/ promoted from claude-test/; magensec-test moves on to $($next.Trim())."
  if ($LASTEXITCODE -ne 0) { throw 'git commit failed.' }
  git -C $Root tag -a $tag -m "magensec $version"
  git -C $Root push -q origin HEAD:main $tag
  if ($LASTEXITCODE -ne 0) { throw 'git push failed.' }
  Write-Host "   Pushed main and $tag. The directory picks up claude/ from main (re-validate in the portal)."
}

# The server half lives in the MagenSec repo. deploy:test snapshots and deploys a release to Test;
# deploy:prod promotes the release that is on Test, so Prod runs exactly what was tried there.
$Environments = @{
  test = @{ Hosts = @('https://test-portal.magensec.app', 'https://api-test.magensec.app') }
  # api.magensec.app still belongs to V1 until cutover, so Prod's V2 health is portal only.
  prod = @{ Hosts = @('https://portal.magensec.app') }
}
$ReleaseRecord = @('MagenSec-V2/infra/releases/latest.txt', 'MagenSec-V2/infra/secrets.manifest.json')

function Find-MagenSec {
  $repo = if ($env:MAGENSEC_REPO) { $env:MAGENSEC_REPO } else { Join-Path (Split-Path $Root -Parent) 'MagenSec' }
  if (-not (Test-Path (Join-Path $repo 'MagenSec-V2/Edge/package.json'))) {
    throw "MagenSec checkout not found at $repo. Set MAGENSEC_REPO to it."
  }
  return (Resolve-Path $repo).Path
}

function Test-Health([string]$Which) {
  Write-Step "Health of $Which"
  $bad = @()
  foreach ($url in $Environments[$Which].Hosts) {
    foreach ($path in '/healthz', '/readyz') {
      $code = 0
      # A fresh deploy can take a few seconds to reach every edge location.
      foreach ($try in 1..5) {
        $code = try { (Invoke-WebRequest "$url$path" -SkipHttpErrorCheck -TimeoutSec 15).StatusCode } catch { 0 }
        if ($code -eq 200) { break }
        Start-Sleep -Seconds 3
      }
      Write-Host "   $url$path $code"
      if ($code -ne 200) { $bad += "$url$path" }
    }
  }
  if ($bad) { throw "Not healthy: $($bad -join ', ')" }
}

function Save-ReleaseRecord([string]$Repo, [string]$Which) {
  Write-Step "Record the $Which release"
  $changed = git -C $Repo status --porcelain -- $ReleaseRecord
  if (-not $changed) { Write-Host '   Nothing changed in the release record; no commit.'; return }
  $release = (Get-Content (Join-Path $Repo $ReleaseRecord[0]) -Raw).Trim()
  # Only the two record files: other work in that checkout is someone else's and stays out.
  git -C $Repo add -- $ReleaseRecord
  git -C $Repo commit -q -m "Record $Which release" -m "$release deployed to $Which by MAGI-Connect build.ps1." -- $ReleaseRecord
  if ($LASTEXITCODE -ne 0) { throw 'git commit failed in the MagenSec repo.' }
  git -C $Repo pull -q --rebase --autostash
  if ($LASTEXITCODE -ne 0) { throw 'git pull --rebase failed in the MagenSec repo; resolve it there, then push.' }
  # Pushing HEAD would also publish whatever else is waiting there, so it is pushed only when it stands alone.
  $branch = git -C $Repo branch --show-current
  $ahead = git -C $Repo rev-list --count origin/main..HEAD
  if ($branch -ne 'main' -or $ahead -ne '1') {
    Write-Host "   Committed, not pushed: the MagenSec repo is on '$branch' with $ahead commits that are not on origin/main. Push them there when they are ready."
    return
  }
  git -C $Repo push -q origin HEAD:main
  if ($LASTEXITCODE -ne 0) { throw 'git push failed in the MagenSec repo.' }
  Write-Host "   Pushed 'Record $Which release' ($release)."
}

function Invoke-Deploy([string]$Which) {
  $repo = Find-MagenSec
  $edge = Join-Path $repo 'MagenSec-V2/Edge'
  if ($Which -eq 'prod' -and -not $Yes) {
    $onTest = (Get-Content (Join-Path $repo $ReleaseRecord[0]) -Raw).Trim()
    $answer = Read-Host "Promote $onTest from Test to Prod? Customers get it at once. [y/N]"
    if ($answer -notmatch '^(y|yes)$') { throw 'Stopped before deploying to Prod.' }
  }
  Write-Step "Deploy MagenSec to $Which (npm run deploy:$Which in $edge)"
  Push-Location $edge
  try {
    # Streamed, not captured: a deploy prints for minutes and the log should show it as it goes.
    & npm run "deploy:$Which" 2>&1 | ForEach-Object { Write-Host "   $_" }
    if ($LASTEXITCODE -ne 0) { throw "npm run deploy:$Which failed (exit $LASTEXITCODE)." }
  } finally { Pop-Location }
  Test-Health $Which
  Save-ReleaseRecord $repo $Which
}

function Show-Status([string]$Claude) {
  Write-Step 'Versions'
  Write-Host "   magensec-test (claude-test/): $(Get-Version 'claude-test')"
  Write-Host "   magensec      (claude/):      $(Get-Version 'claude')"
  Write-Step 'Installed plugins'
  Invoke-Native $Claude @('plugin', 'list') -AllowFail | Out-Null
  Write-Step 'MCP servers'
  Invoke-Native $Claude @('mcp', 'list') -AllowFail | Out-Null
}

$logs = Join-Path $Root 'logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$log = Join-Path $logs ("{0:yyyyMMdd-HHmmss}-{1}.log" -f (Get-Date), $Command)
Start-Transcript -Path $log -UseMinimalHeader | Out-Null
$failed = $false
$lock = $null
try {
  # Commands that change the plugin, the repos or an environment run one at a time: two overlapping
  # releases each deploy and each publish a version.
  if ($Command -in 'build', 'promote', 'publish', 'deploy', 'release', 'reset') {
    try { $lock = [System.IO.File]::Open((Join-Path $logs '.lock'), 'OpenOrCreate', 'ReadWrite', 'None') }
    catch { throw 'Another build.ps1 run is changing things in this folder. Wait for it to finish (see logs/).' }
  }
  if ($Command -eq 'help') { Get-Help $PSCommandPath -Detailed; return }
  $claude = if ($Command -in 'check', 'reset', 'pack', 'deploy') { $null } else { Find-Claude }
  if ($claude) { Write-Host "Claude Code: $claude" }
  switch ($Command) {
    'build' {
      Write-Step 'Bump the build number'
      $version = (Invoke-Engine @('version', 'build')).Trim()
      Test-Plugin $claude 'claude-test'
      Install-TestPlugin $claude
      New-Bundle 'test'
      Write-Step "Built magensec-test $version"
      Write-Host '   In Claude Code: run /reload-plugins (or start a new session), then /magensec-test:start.'
      Write-Host '   The first time, sign in to plugin:magensec-test:magensec-test with /mcp.'
    }
    'install' { Test-Plugin $claude 'claude-test'; Install-TestPlugin $claude }
    'pack'    { New-Bundle $Target }
    'promote' { Invoke-Promote $claude }
    'publish' { Invoke-Publish $claude }
    'deploy'  {
      Invoke-Deploy $Target
      if ($Target -eq 'test') { Write-Host '   Next: ./build.ps1 to install magensec-test, then try it against Test.' }
    }
    'release' {
      # Check publishing can work before Prod changes, so Prod never waits on its plugin.
      Assert-PublishReady
      if (-not $Yes) {
        $answer = Read-Host "Deploy the release on Test to Prod, then publish magensec $(Get-PublishVersion)? [y/N]"
        if ($answer -notmatch '^(y|yes)$') { throw 'Stopped; nothing was deployed or published.' }
        $script:Yes = $true
      }
      Invoke-Deploy 'prod'
      Invoke-Publish $claude
    }
    'check'   { Invoke-Engine @('check') | Out-Null }
    'reset'   { Invoke-Engine @('reset') | Out-Null }
    'status'  { Show-Status $claude }
  }
} catch {
  $failed = $true
  Write-Host "`nFAILED: $($_.Exception.Message)" -ForegroundColor Red
} finally {
  if ($lock) { $lock.Dispose() }
  Stop-Transcript | Out-Null
  Write-Host "Log: $log"
}
if ($failed) { exit 1 }
