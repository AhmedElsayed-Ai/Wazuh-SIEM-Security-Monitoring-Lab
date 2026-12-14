# March 2026 Security Fundamentals — endpoint monitoring evidence

A separate early academic exercise dated March 5, 2026, preceding the October–November enterprise assessment. The supplied three dashboard screenshots and Security Fundamentals assignment were reviewed. This is not a new production deployment or a before/after comparison with the later lab.

| Dashboard view | Observed value |
| --- | --- |
| CIS Microsoft Windows 11 Enterprise Benchmark v3.0.0 | 482 checks: 124 passed, 349 failed, 9 not applicable; displayed score 26% |
| File Integrity Monitoring inventory | 12 files; 7,611 Windows Registry entries |
| Vulnerability Detection summary | 0 Critical, 0 High, 1 Medium, 0 Low, 0 Pending |

The compliance score represents a point-in-time baseline, not a security rating or evidence that 349 separate vulnerabilities were discovered. The inventory counts do not prove continuous event ingestion or monitoring coverage. No CVE identifier, remediation or follow-up scan is asserted from the summary.

The assignment described agent-based and agentless monitoring, self-managed versus hosted deployment, and compared Wazuh with Splunk Enterprise Security, IBM QRadar, Microsoft Sentinel and Security Onion. These were academic comparisons, not hands-on experience with those other products. The Security Onion challenge has no installation evidence in the supplied submission.

## Troubleshooting follow-up

Review failed configuration checks by control and applicability, confirm agent state and FIM scope, prioritize the reported vulnerability using its actual CVE and asset exposure, and retest after approved changes. These are proposed checks, not historical fixes.

[Structured observations](../evidence/march-2026-baseline.csv) · [Reconstructed visual summary](../assets/march-2026-baseline.svg)

The original screenshots contain device and browser details; privacy-safe crops were prepared locally. The SVG is a newly drawn summary of the observed counts, not an original screenshot. Raw screenshot publication is intentionally excluded.
