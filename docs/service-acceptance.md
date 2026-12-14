# Monitoring service acceptance and recovery boundaries

**Academic Wazuh lab | November 1–2, 2026**

This addendum incorporates the original Nmap, API and TLS outputs provided with the final IT3B submission. It distinguishes availability, authentication, transport and security configuration instead of treating a single HTTP or port result as proof of full service health.

| Validation layer | Observed evidence | What it establishes | What remains open |
| --- | --- | --- | --- |
| Agent transport | TCP 1514 open in Nmap output; two Windows agents Active in existing screenshot | Point-in-time connection evidence | Continuous ingestion, event correlation and indexing |
| Enrollment | TCP 1515 closed | Scoped enrollment exposure removed | Future authorized onboarding workflow |
| Dashboard API | HTTP 401 Unauthorized, JSON message Authentication required | Selected unauthenticated request rejected | Full authorization testing, functional user sessions |
| HTTPS protocols | TLS 1.2 and 1.3 offered; SSLv2/v3, TLS 1.0/1.1 not offered | Observed protocol availability | Certificate trust, CBC policy, missing HSTS |
| TLS diagnostic tooling | Non-empty output logfile error in one run; separately dated log completed | Tool/file handling issue distinguishable from endpoint failure | No new test executed during portfolio review |
| Historical index recovery | Prior directory retained; service access reported restored | Data-preserving recovery approach | Old security-event restoration and backup recovery not demonstrated |
| OS integrity | Corrupt package metadata and journal documented | Residual reliability risk | Repair and verified patch cycle |

The original output excerpts and full validation matrix are maintained once in the parent project: [independent validation](https://github.com/AhmedElsayed-Ai/Enterprise-Cybersecurity-Assessment-Lab/blob/main/docs/independent-validation.md) and [selected source output](https://github.com/AhmedElsayed-Ai/Enterprise-Cybersecurity-Assessment-Lab/blob/main/evidence/selected-validation-output.txt).

## Proposed operational acceptance checklist

Confirm service health, expected endpoint status and authenticated dashboard workflow; review event timestamps and indexing for an authorized benign test event; verify the backup and recovery procedure; record residual findings. These checks are recommendations, not completed tests. No new live configuration changes were performed during the portfolio update.
