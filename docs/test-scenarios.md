# Test Scenarios

## Test 1: File Creation Detection

**Objective:** Verify that Wazuh detects a new file.

Steps:
1. Create a harmless test file in the monitored directory.
2. Open the Wazuh dashboard.
3. Check the security alerts.
4. Verify that the file creation event is recorded.

Expected result: Wazuh generates a File Integrity Monitoring alert.

## Test 2: VirusTotal Integration

**Objective:** Verify VirusTotal enrichment.

Steps:
1. Trigger a supported FIM event.
2. Check the Wazuh integration logs.
3. Verify whether the VirusTotal lookup was successful.
4. Record the returned detection information.

Expected result: VirusTotal returns a hash reputation result, subject to API availability and rate limits.

## Test 3: Active Response

**Objective:** Verify the response script.

Steps:
1. Use an isolated test environment.
2. Trigger a controlled test event.
3. Check the Active Response logs.
4. Verify the quarantine result.

Expected result: The configured response script executes and records its result.

## Test 4: Error Handling

**Objective:** Verify that errors are recorded.

Steps:
1. Test a controlled invalid input in a safe test environment.
2. Check the response script logs.
3. Record the error message.

Expected result: The script handles the error without silently failing.

## Evidence

Add screenshots of:
- Wazuh FIM alert
- VirusTotal lookup
- Active Response execution
- Quarantined test file
