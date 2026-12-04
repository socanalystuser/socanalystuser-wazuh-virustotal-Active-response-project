# Wazuh + VirusTotal Integration with Automated Active Response

Automated malware detection and remediation pipeline built on **Wazuh SIEM**, using **File Integrity Monitoring (FIM)** to trigger real-time **VirusTotal** hash lookups, and **Active Response** to automatically quarantine/remove confirmed malicious files — with no analyst intervention required. Built and validated on both **Linux (Amazon Linux)** and **Windows** endpoints.

---

## Table of Contents
- [Overview](#overview)
- [Problem](#problem)
- [Architecture](#architecture)
- [How It Works](#how-it-works)
- [Tech Stack](#tech-stack)
- [Repository Structure](#repository-structure)
- [Setup](#setup)
- [Configuration](#configuration)
- [Active Response Scripts](#active-response-scripts)
- [Testing the Pipeline](#testing-the-pipeline)
- [Results](#results)
- [Challenges & Lessons Learned](#challenges--lessons-learned)
- [Future Improvements](#future-improvements)

---

## Overview

Most SIEM deployments can detect *that* a file changed — but they don't tell you *whether that file is actually dangerous*, and they definitely don't act on it by themselves. This project closes that gap end-to-end:

**Detect → Enrich → Decide → Respond** — fully automated, in seconds, not hours.

---

## Problem

Default Wazuh FIM alerts on file creation/modification, but requires a human analyst to manually check the file against threat intelligence and manually remediate it. That's slow, inconsistent, and doesn't scale — especially outside business hours when no analyst is watching.

---

## Architecture

```
 ┌─────────────┐     ┌──────────────┐     ┌────────────────┐     ┌────────────────────┐
 │   Endpoint   │────▶│  Wazuh FIM   │────▶│  VirusTotal     │────▶│  Active Response    │
 │ (Linux/Win)  │     │  (syscheck)  │     │  Hash Lookup    │     │  (Quarantine/Remove)│
 └─────────────┘     └──────────────┘     └────────────────┘     └────────────────────┘
        │                    │                     │                        │
   File created/       Wazuh manager         Integration script      If malicious verdict:
   modified in a       detects the event     submits file hash to    active-response script
   monitored path      and generates an      VirusTotal API and      fires automatically —
                        alert                 parses the verdict      no analyst needed
```

1. **Detection** — Wazuh's `syscheck` (FIM) module watches specified directories for file creation/modification.
2. **Enrichment** — On a triggered FIM event, Wazuh's built-in VirusTotal integration submits the file's hash to the VirusTotal API.
3. **Decision** — If VirusTotal returns a positive detection count above the configured threshold, Wazuh fires a custom rule matching that integration response.
4. **Response** — That rule triggers an **Active Response** command, which runs a remediation script directly on the affected endpoint — quarantining or deleting the malicious file automatically.

---

## How It Works

| Stage | Component | What Happens |
|---|---|---|
| 1. Monitor | `syscheck` (ossec.conf) | Watches configured directories for file changes |
| 2. Detect | Wazuh Manager | Generates an FIM alert when a new/modified file is found |
| 3. Enrich | VirusTotal Integration | Sends the file hash to VirusTotal's API, receives a detection verdict |
| 4. Correlate | Custom Wazuh Rule | Matches on VirusTotal's "positive detections" field in the integration response |
| 5. Respond | Active Response Script | Automatically quarantines/deletes the file and logs the action |

---

## Tech Stack

- **Wazuh** (Manager + Agents) — SIEM / XDR platform
- **VirusTotal API** — threat intelligence / hash reputation lookup
- **Active Response** (Wazuh) — automated remediation engine
- **Bash** — Linux active-response scripting
- **PowerShell / Batch** — Windows active-response scripting
- **Amazon Linux** and **Windows Server** — tested endpoint operating systems

---

## Repository Structure

```
wazuh-virustotal-integration/
├── README.md
├── config/
│   └── ossec.conf.example        # Sanitized manager config: FIM + VT integration + AR mapping
├── scripts/
│   ├── remove-threat-linux.sh    # Active response script for Linux endpoints
│   └── remove-threat-windows.ps1 # Active response script for Windows endpoints
└── docs/
│   └── architecture.md           # Extended architecture notes / diagram
│   ├── installation-guide.md
│   ├── test-scenarios.md
│   └── security-considerations.md
```

---

## Setup

1. **Install Wazuh** (Manager + Agent) — follow the [official Wazuh installation guide](https://documentation.wazuh.com/current/installation-guide/index.html) if not already deployed.
2. **Get a VirusTotal API key** — sign up at [virustotal.com](https://www.virustotal.com) and generate a free or paid API key (note: the free tier has a request-rate limit, worth knowing before testing at scale).
3. **Configure FIM** on the endpoints you want monitored — see `config/ossec.conf.example` for the `<syscheck>` block.
4. **Add the VirusTotal integration block** to your manager's `ossec.conf` (see [Configuration](#configuration) below), inserting your real API key.
5. **Deploy the active response scripts** — copy `scripts/remove-threat-linux.sh` to `/var/ossec/active-response/bin/` on Linux agents (or the Windows equivalent path for `remove-threat-windows.ps1`), and register them in `ossec.conf`.
6. **Restart the Wazuh manager**: `sudo systemctl restart wazuh-manager`
7. **Test** — see [Testing the Pipeline](#testing-the-pipeline) below.

---

## Configuration

The core of this project is three linked blocks inside `ossec.conf`: **FIM**, the **VirusTotal integration**, and the **Active Response** mapping. See the full example in [`config/ossec.conf.example`](config/ossec.conf.example).

> ⚠️ Never commit a real API key. Always use a placeholder like `YOUR_API_KEY_HERE` in any config you share or commit.

---

## Active Response Scripts

Two scripts handle remediation depending on the endpoint OS:

- **`scripts/remove-threat-linux.sh`** — quarantines the flagged file (moves it to a restricted-access quarantine directory) and logs the action with a timestamp and original file hash for later review.
- **`scripts/remove-threat-windows.ps1`** — equivalent quarantine logic for Windows endpoints using PowerShell.

Both scripts are intentionally conservative: they **quarantine rather than permanently delete**, so a false positive doesn't destroy a legitimate file — it can be manually restored after review.

---

## Testing the Pipeline

1. Create a harmless test file using the [EICAR test string](https://www.eicar.org/download-anti-malware-testfile/) (a standard, safe file used industry-wide to test antivirus/detection pipelines — it is NOT real malware) in a monitored directory.
2. Confirm Wazuh generates an FIM alert for the new file.
3. Confirm the VirusTotal integration fires and returns a detection verdict in the Wazuh alert log.
4. Confirm the Active Response script executes and the file is moved to quarantine.
5. Check `/var/ossec/logs/active-responses.log` to confirm the action was logged.

---

## Results

- Reduced mean time to respond (MTTR) for file-based malware threats from a manual, analyst-dependent process to a fully automated response completing in seconds.
- Validated end-to-end on both Linux (Amazon Linux) and Windows endpoints.
- Now used as the basis for a hands-on training module for SOC analyst trainees.

---

## Challenges & Lessons Learned

- **Config corruption during setup**: Adding the VirusTotal integration block initially introduced a nested/duplicate `<ossec_config>` root tag in `ossec.conf`, which caused the Wazuh manager service to fail to start entirely. Root cause was inserting the integration block outside the existing root tag structure rather than nesting it correctly. Resolved by rebuilding the manager configuration cleanly rather than patching the broken file, to guarantee a known-good baseline.
- **False positive handling**: Early testing showed the importance of a quarantine-first (not delete-first) response design, since an aggressive delete action on a false positive could cause unnecessary disruption.
- **Cross-platform active response differences**: Windows and Linux required separate script implementations due to differing file system permission models and scripting environments (PowerShell vs Bash).

---

## Future Improvements

- Add an LLM-based layer to auto-generate a human-readable incident summary whenever active response fires (in progress — see related project).
- Extend detection to network-based IOCs, not just file hashes.
- Add Slack/email notification on every active-response trigger for visibility even when quarantining automatically.

---

## Author

Built as part of ongoing cybersecurity training content development and hands-on lab work.
