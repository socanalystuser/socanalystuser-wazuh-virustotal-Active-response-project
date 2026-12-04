# Installation Guide

## 1. Project Requirements

- Wazuh Manager
- Wazuh Agent
- VirusTotal account and API key
- Linux endpoint for Bash testing
- Windows endpoint for PowerShell testing
- Internet connectivity for VirusTotal API requests

## 2. Configure Wazuh File Integrity Monitoring

Enable monitoring of a dedicated test directory on the endpoint.

Verify that Wazuh detects newly created and modified files.

## 3. Configure VirusTotal Integration

Configure the VirusTotal integration on the Wazuh Manager.

Use a placeholder in shared configuration files:

`YOUR_VIRUSTOTAL_API_KEY`

Never upload your real API key to GitHub.

## 4. Configure Active Response

Register the appropriate response script for the endpoint operating system.

Check script permissions and validate its input format before enabling automated response.

## 5. Restart and Verify

Restart the relevant Wazuh services after validating the configuration.

Check the Wazuh logs and dashboard for errors and successful integration events.

## 6. Testing

Use the harmless EICAR test file in an isolated lab environment.

Verify:
- File Integrity Monitoring alert
- VirusTotal lookup result
- Active Response execution
- Quarantine result
- Active Response log entry

## 7. Important Note

Configuration details can vary by Wazuh version and operating system. Follow the official Wazuh documentation and validate every configuration before deployment.
