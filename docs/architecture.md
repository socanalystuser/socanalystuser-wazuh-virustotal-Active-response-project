# Architecture Notes

## Data Flow

1. **File event occurs** on a monitored endpoint (Linux or Windows) — a new file is created or an existing one is modified inside a directory covered by `<syscheck>`.
2. **Wazuh Agent** detects the change (via real-time FIM if enabled, or on the next scheduled scan) and forwards the event to the **Wazuh Manager**.
3. **Wazuh Manager** generates an FIM alert (rule group `syscheck`) and, because of the configured `<integration name="virustotal">` block, automatically submits the affected file's hash to the **VirusTotal API**.
4. **VirusTotal** returns a JSON response including a `positives` count (how many antivirus engines flagged the file as malicious out of the total scanned).
5. Wazuh writes this integration response back into the alert pipeline. A **custom rule** (in `local_rules.xml`) matches on `virustotal.positives` being greater than 0, and assigns it a high severity level.
6. That custom rule ID is bound to an **Active Response** command in `ossec.conf`, which — the moment the rule fires — executes the appropriate OS-specific remediation script **directly on the affected endpoint**.
7. The remediation script moves the file into a locked-down quarantine directory (not deleted outright, to protect against false positives), logs the action with a timestamp and SHA-256 hash, and exits.

## Design Decisions

- **Quarantine over delete**: chosen deliberately so a false positive doesn't cause permanent data loss. Quarantined files can be manually reviewed and restored.
- **Hash-based detection**: VirusTotal lookups are performed on file hashes (not full file uploads), which is faster and avoids sending potentially sensitive file contents to a third-party service.
- **OS-specific scripts**: Linux and Windows have fundamentally different scripting environments and permission models, so remediation logic is implemented separately for each rather than trying to force a single cross-platform script.

## Known Limitations

- Free-tier VirusTotal API keys are rate-limited (typically 4 requests/minute), which can create a backlog on endpoints with high file-change volume.
- Hash-based detection will not catch entirely novel malware with no existing VirusTotal record (zero-day). This pipeline is a detection *layer*, not a complete defense — it should sit alongside other controls (see the "Defense in Depth" model).
- The current implementation only monitors file-based threats via FIM; it does not cover network-based indicators of compromise.
