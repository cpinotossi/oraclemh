[CmdletBinding()]
param(
    [string]$ParticipantCount,
    [string]$ConfigurationPath = (Join-Path $PSScriptRoot '../environments/workshop.json')
)

$ErrorActionPreference = 'Stop'
$configuration = Get-Content -LiteralPath $ConfigurationPath -Raw | ConvertFrom-Json
if ($configuration.participantCount -isnot [long] -and $configuration.participantCount -isnot [int]) {
    throw 'workshop.json participantCount must be an integer from 1 through 7.'
}
if ($configuration.participantCount -lt 1 -or $configuration.participantCount -gt 7) {
    throw 'workshop.json participantCount must be an integer from 1 through 7.'
}
if ($PSBoundParameters.ContainsKey('ParticipantCount')) {
    if ($ParticipantCount -cnotmatch '^[1-7]$') {
        throw 'participant_count must be an integer from 1 through 7.'
    }
    return [int]$ParticipantCount
}
return [int]$configuration.participantCount
