$ErrorActionPreference = 'Stop'
$target = Join-Path $PSScriptRoot '../Get-WorkshopParticipantCount.ps1'
$directory = Join-Path ([IO.Path]::GetTempPath()) "workshop-count-$([guid]::NewGuid())"
[IO.Directory]::CreateDirectory($directory) | Out-Null
$configuration = Join-Path $directory 'workshop.json'
try {
    foreach ($count in @(1, 7)) {
        @{ participantCount = $count } | ConvertTo-Json | Set-Content -LiteralPath $configuration
        if ((& $target -ConfigurationPath $configuration) -ne $count) { throw 'Configuration default was not used.' }
        foreach ($override in @(1, 7)) {
            if ((& $target -ConfigurationPath $configuration -ParticipantCount $override) -ne $override) {
                throw 'Explicit participant count did not override the configuration.'
            }
        }
    }
    foreach ($invalid in @('', '0', '8', '-1', '1.5', '01', 'true', '1; exit')) {
        $rejected = $false
        try { & $target -ConfigurationPath $configuration -ParticipantCount $invalid | Out-Null }
        catch { $rejected = $_.Exception.Message -match 'participant_count must' }
        if (-not $rejected) { throw "Invalid participant override was accepted: $invalid" }
    }
    foreach ($invalid in @('null', 'true', '"1"', '1.5', '0', '8')) {
        [IO.File]::WriteAllText($configuration, "{`"participantCount`":$invalid}")
        $rejected = $false
        try { & $target -ConfigurationPath $configuration -ParticipantCount 1 | Out-Null }
        catch { $rejected = $_.Exception.Message -match 'workshop.json participantCount must' }
        if (-not $rejected) { throw "Invalid configuration was accepted: $invalid" }
    }
    'PASS: defaults and overrides 1/7; invalid, fractional, missing, string and boolean counts rejected.'
} finally {
    [IO.Directory]::Delete($directory, $true)
}
