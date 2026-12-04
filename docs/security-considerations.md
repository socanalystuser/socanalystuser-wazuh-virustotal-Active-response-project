# Security Considerations

1. Never upload API keys, passwords or tokens to GitHub.
2. Use environment-specific configuration.
3. Restrict permissions on Active Response scripts.
4. Test scripts in an isolated virtual machine.
5. Prefer quarantine over permanent deletion.
6. Log all response actions.
7. Validate alert data before processing file paths.
8. Review false positives before restoring or deleting files.
9. Do not expose Wazuh Manager services to the public internet.
10. Validate TLS certificates in production environments.

## Lab Disclaimer

This project is intended for authorized cybersecurity testing and educational purposes.

Automated response should only be enabled after controlled testing and validation.
