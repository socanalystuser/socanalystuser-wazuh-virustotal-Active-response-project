# remove-threat-windows.ps1
# Wazuh Active Response script (Windows) — quarantines a file confirmed
# malicious by the VirusTotal integration, rather than deleting it outright.
#
# Deploy to: C:\Program Files (x86)\ossec-agent\active-response\bin\remove-threat-windows.ps1
# Registered as a Wazuh active-response command in ossec.conf.
#
# Wazuh passes a JSON payload on stdin describing the triggering alert.

$QuarantineDir = "C:\ProgramData\ossec-agent\quarantine"
$LogFile = "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"

if (!(Test-Path $QuarantineDir)) {
    New-Item -ItemType Directory -Path $QuarantineDir -Force | Out-Null
}

$InputJson = [Console]::In.ReadToEnd()
$Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

try {
    $Alert = $InputJson | ConvertFrom-Json
    # Adjust this field path to match how your VirusTotal rule
    # surfaces the file path in the decoded alert.
    $FilePath = $Alert.parameters.alert.syscheck.path
} catch {
    Add-Content -Path $LogFile -Value "$Timestamp - ERROR - Could not parse alert payload"
    exit 1
}

if ([string]::IsNullOrEmpty($FilePath)) {
    Add-Content -Path $LogFile -Value "$Timestamp - ERROR - No file path found in alert payload"
    exit 1
}

if (Test-Path $FilePath) {
    $FileHash = (Get-FileHash -Path $FilePath -Algorithm SHA256).Hash
    $QuarantineName = "$(Split-Path $FilePath -Leaf)_$(Get-Date -Format yyyyMMddHHmmss)"
    $QuarantinePath = Join-Path $QuarantineDir $QuarantineName

    Move-Item -Path $FilePath -Destination $QuarantinePath -Force
    icacls $QuarantinePath /inheritance:r /grant:r "SYSTEM:F" | Out-Null

    Add-Content -Path $LogFile -Value "$Timestamp - QUARANTINED - Original: $FilePath | SHA256: $FileHash | Quarantine: $QuarantinePath"
} else {
    Add-Content -Path $LogFile -Value "$Timestamp - SKIPPED - File no longer exists: $FilePath"
}

exit 0
