#Requires -Version 7.3
<#
.SYNOPSIS
    DE: Lokale Serien mit echten Arbeitsordnern und synthetischen Ergebnissen testen.
    EN: Test local series with real worktrees and synthetic results.
#>
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = Join-Path ([IO.Path]::GetTempPath()) "parallel series $([guid]::NewGuid())"
$repo = Join-Path $root 'repository'
$runtime = Join-Path $root 'runtime'
$manifest = Join-Path $root 'campaign.json'
$config = Join-Path $root 'runner.json'
$state = Join-Path $runtime 'parallel-campaign-state.json'
$coordinator = Join-Path $PSScriptRoot '../scripts/orchestrate-parallel-autonomous-runs.ps1'
$runner = Join-Path $PSScriptRoot 'fixture-worker.ps1'

function Assert-Series($Test, $Message) {
    if (-not $Test) { throw $Message }
}
function Write-SeriesJson($Path, $Value) {
    $Value | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $Path -Encoding utf8NoBOM
}
function Read-SeriesState {
    return Get-Content -LiteralPath $state -Raw | ConvertFrom-Json -AsHashtable
}
function Invoke-SeriesAction($Action, [switch] $Reject) {
    $output = @(& pwsh -NoProfile -File $coordinator -Action $Action -Manifest $manifest -RunnerConfig $config -RuntimeRoot $runtime 2>&1)
    Assert-Series (($LASTEXITCODE -ne 0) -eq $Reject.IsPresent) "$Action returned $LASTEXITCODE. $output"
}
function New-SeriesWorker($Id,$Length) {
    $items = @(foreach ($n in 1..$Length) {
        @{
            runId = [guid]::NewGuid().ToString()
            featureInput = "volume-$n.md"
            normalizedSha256 = (Get-FileHash (Join-Path $repo "volume-$n.md")).Hash.ToLowerInvariant()
            handoffPath = "volume-$n.txt"
            resourceKey = if ($n -eq 2) { 'printer' } else { "$Id-$n" }
        }
    })
    return @{
        workerId=$Id; runId=$items[0].runId; repository=$repo; baseRef='main'; baseWorkerId=$null
        branch="parallel/$Id"; featureInput=$items[0].featureInput; dependsOn=@(); handoffs=@(); series=$items
    }
}
function Invoke-SeriesGit([string[]] $Arguments) {
    $actual = (& git -C $repo rev-parse --show-toplevel).Trim()
    Assert-Series ((Resolve-Path $actual).Path -eq (Resolve-Path $repo).Path) 'unexpected fixture repository'
    & git -C $repo @Arguments | Out-Null
    Assert-Series ($LASTEXITCODE -eq 0) "git $Arguments"
}

try {
    [void](New-Item -ItemType Directory -Path $repo)
    & git -C $repo init -b main | Out-Null
    $repo = (& git -C $repo rev-parse --show-toplevel).Trim()
    Invoke-SeriesGit @('config','user.name','Local Series')
    Invoke-SeriesGit @('config','user.email','series@example.invalid')
    Invoke-SeriesGit @('config','core.autocrlf','false')
    foreach ($n in 1..3) { [IO.File]::WriteAllText((Join-Path $repo "volume-$n.md"), "$n") }
    $preset = Join-Path $repo '.specify/presets/autonomous-run-governance'
    foreach ($file in @('commands/speckit.autonomous.md','scripts/validate-autonomous-run-state.ps1','scripts/validate-autonomous-run-state.sh')) {
        $path = Join-Path $preset $file
        [void](New-Item -ItemType Directory -Path (Split-Path $path) -Force)
        'Fixture' | Set-Content $path
    }
    $presetFile = Join-Path $preset 'preset.yml'
    'preset:', '  version: "0.2.2"', '  file: "commands/speckit.autonomous.md"' | Set-Content $presetFile
    Write-SeriesJson (Join-Path $repo '.specify/presets/.registry') @{presets=@{'autonomous-run-governance'=@{
        version='0.2.2'; enabled=$true; manifest_hash="sha256:$((Get-FileHash $presetFile).Hash.ToLowerInvariant())"
    }}}
    Invoke-SeriesGit @('add','.')
    Invoke-SeriesGit @('commit','-m','test: bind inputs')
    $campaign = @{
        schemaVersion='1.2'; campaignId=[guid]::NewGuid().ToString(); name='library'; topology='IndependentFeatures'
        deliveryMode='LocalImplementation'; maxConcurrency=2; runnerProfile='local'; requireAutonomousPreset=$true
        intakeReview=@{required=$false}; workers=@((New-SeriesWorker 'short' 2),(New-SeriesWorker 'long' 3))
        consolidation=@{mergeOrder=@('short','long'); humanSelectionRequired=$false; allReadyBarrier=$true}
    }
    Write-SeriesJson $manifest $campaign
    Write-SeriesJson $config @{schemaVersion='1.1';profiles=@{local=@{
        agentFamily='Fixture'; executable='pwsh'; model=$null; reasoningEffort=$null
        arguments=@('-NoProfile','-File',$runner,'-CampaignId','{campaignId}','-WorkerId','{workerId}',
            '-RunId','{runId}','-AttemptId','{attemptId}','-Worktree','{worktree}','-ResultFile','{resultFile}',
            '-SeriesInput','{featureInput}','-Mode','Completed','-DelayMilliseconds','900')
    }}}
    Invoke-SeriesAction Validate
    if (-not $IsWindows) {
        $shim = Join-Path $PSScriptRoot '../scripts/orchestrate-parallel-autonomous-runs.sh'
        & bash $shim -Action Validate -Manifest $manifest -RunnerConfig $config
        Assert-Series ($LASTEXITCODE -eq 0) 'Bash validation failed'
    }
    Invoke-SeriesAction Start
    $data = Read-SeriesState
    Assert-Series ($data.status -eq 'Completed' -and (Test-Path "$runtime/worktrees/short/volume-2.txt")) 'Second step did not consume first uncommitted output'
    Assert-Series ([IO.File]::ReadAllText("$runtime/worktrees/long/volume-3.txt") -ceq 'seed/1/2/3') 'Broken chain'
    Assert-Series ($data.maximumObservedConcurrency -eq 2) 'Independent workers did not overlap'
    Assert-Series ($data.workers[0].series.Count -eq 2 -and $data.workers[1].series.Count -eq 3) 'Incorrect series lengths'
    foreach ($w in $data.workers) {
        Assert-Series ((& git -C $w.worktree rev-parse HEAD) -eq (& git -C $repo rev-parse HEAD)) 'Feature commit'
        foreach ($step in $w.series) {
            Assert-Series ($step.status -eq 'Completed' -and $step.attempts.Count -eq 1) 'Missing step evidence'
            Assert-Series ($step.handoffSha256 -ceq (Get-FileHash (Join-Path $w.worktree $step.handoffPath)).Hash.ToLowerInvariant()) 'Bad handoff'
        }
    }
    Write-Output 'PASS: independent local series'
    # Pause an actual second campaign while both first steps run.
    foreach ($worker in $campaign.workers) { $worker.branch += '-retry' }
    $campaign.campaignId = [guid]::NewGuid().ToString()
    $campaign.workers[1].series[1].handoffFiles = @('extra-2.txt')
    $runtime = Join-Path $root 'resume'
    $state = Join-Path $runtime 'parallel-campaign-state.json'
    Write-SeriesJson $manifest $campaign
    # DE: Der Hintergrundjob erfasst die vier Pfade beim Start.
    # EN: Capture the four path values when the background job starts.
    $job = Start-Job -ScriptBlock {
        & pwsh -NoProfile -File $using:coordinator -Action Start -Manifest $using:manifest -RunnerConfig $using:config -RuntimeRoot $using:runtime
        if ($LASTEXITCODE) { throw 'Background coordinator failed' }
    }
    try {
        $limit = [DateTime]::UtcNow.AddSeconds(35)
        do {
            Start-Sleep -Milliseconds 80
            if (Test-Path -LiteralPath $state) {
                $active = Read-SeriesState
                if (@($active.workers | Where-Object status -eq 'Running').Count -eq 2) { break }
            }
        } while ([DateTime]::UtcNow -lt $limit -and $job.State -eq 'Running')
        Invoke-SeriesAction Stop
        Invoke-SeriesAction Resume -Reject
        $null = Wait-Job $job -Timeout 45
        Receive-Job $job | Out-Null
        Assert-Series ($job.State -eq 'Completed') 'Stop was not cooperative'
    } finally { Remove-Job $job -Force }
    $paused = Read-SeriesState
    Assert-Series ($paused.status -eq 'PausedByUser') 'No pause between steps'
    $prefix = $paused.workers[1].series[0].attempts[0]
    $first = Join-Path $prefix.worktree 'volume-1.txt'
    $saved = [IO.File]::ReadAllBytes($first)
    [IO.File]::Delete($first)
    Invoke-SeriesAction Resume -Reject
    [IO.File]::WriteAllText($first,'changed')
    Invoke-SeriesAction Resume -Reject
    [IO.File]::WriteAllBytes($first,$saved)
    $receipt = [IO.File]::ReadAllBytes($prefix.resultPath)
    [IO.File]::AppendAllText($prefix.resultPath,' ')
    Invoke-SeriesAction Resume -Reject
    [IO.File]::WriteAllBytes($prefix.resultPath,$receipt)
    $runnerBinding = [IO.File]::ReadAllBytes($config)
    [IO.File]::AppendAllText($config,' ')
    Invoke-SeriesAction Resume -Reject
    [IO.File]::WriteAllBytes($config,$runnerBinding)
    $flag = Join-Path $prefix.worktree 'fail-2'
    [IO.File]::WriteAllText($flag,'fail')
    Invoke-SeriesAction Resume
    $failed = Read-SeriesState
    Assert-Series ($failed.status -eq 'Failed' -and $failed.workers[0].status -eq 'Completed') 'Local failure poisoned unrelated series'
    $other = $failed.workers[0].series[1].attempts[0]
    [IO.File]::Delete($flag)
    Invoke-SeriesAction Resume
    $finished = Read-SeriesState
    $retried = $finished.workers[1].series[1].attempts
    Assert-Series ($finished.status -eq 'Completed' -and $retried.Count -eq 2 -and
        $retried[0].exitCode -eq 19 -and $retried[1].status -eq 'Completed' -and
        $retried[0].attemptId -ne $retried[1].attemptId) 'Retry did not preserve failed attempt'
    Assert-Series ($finished.workers[0].series[1].attempts[0].attemptId -eq $other.attemptId -and
        $finished.workers[1].series[0].attempts[0].attemptId -eq $prefix.attemptId) 'Valid work was repeated'
    Assert-Series ($retried[0].startedAt -ge $other.finishedAt -and $retried[1].files.Count -eq 2) 'Shared resource or additional file not bound'
    Invoke-SeriesAction Status
    [IO.File]::AppendAllText((Join-Path $prefix.worktree 'extra-2.txt'),'x')
    Invoke-SeriesAction Status -Reject
    $campaign.workers[1].series[1].runId = $campaign.workers[0].runId
    Write-SeriesJson $manifest $campaign
    Invoke-SeriesAction Validate -Reject
    Write-Output 'PASS: pause, lock, input chain, shared resource, stale results and isolated retry'
} finally {
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
}
