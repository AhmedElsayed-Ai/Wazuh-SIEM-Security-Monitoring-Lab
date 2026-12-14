# Wazuh SIEM & Endpoint Security Monitoring Lab

**Ahmed Elsayed** · triOS College · Academic IT Portfolio · October–November 2026

A focused case study from the enterprise cybersecurity academic lab, demonstrating Wazuh manager operation, endpoint enrollment verification, service hardening and vulnerability retesting. All systems are student-controlled virtual machines.

## Architecture

```mermaid
flowchart LR
    S[Windows Server 2022 / SRV2022] -->|Agent communication| M[Ubuntu 24.04 / Wazuh Manager]
    E[Windows 11 / WIN11-LAB] -->|Agent communication| M
    M --> I[Wazuh Indexer / Dashboard]
    K[Kali assessment host] -. authorized assessment .-> M
```

## Verified outcomes

- Wazuh manager service reported active after restart.
- Enrollment service was disabled and TCP 1515 was not listening in the captured local check; the original systems documentation also records external closure.
- Agent list showed SRV2022 (ID 002) and WIN11-LAB (ID 003) as Active. Local manager entry (ID 000) is not a third monitored endpoint. Kali (ID 004) was listed as Never connected.
- The initial unauthenticated enrollment finding (CVSS 7.5, QoD 99%) was absent in the subsequent OpenVAS report.
- Ubuntu scan counts changed from 3 high / 4 medium / 6 low to 2 high / 4 medium / 3 low. Remaining low-confidence SSH matches and system maintenance issues require review.
- A later unauthenticated dashboard API request returned HTTP 401; only the tested endpoint was validated.

## Execution evidence

### Enrollment service disabled and Windows agents active

![Wazuh enrollment and agent status](screenshots/wazuh_enrollment_closed_and_agents_active.png)

### Scanner validation

![Ubuntu latest scan report](screenshots/openvas_ubuntu_latest_report.png)

| Evidence | File |
|---|---|
| Ubuntu baseline report | [PDF](reports/Ubuntu_Wazuh_BEFORE_OpenVAS.pdf) |
| Ubuntu retest report | [PDF](reports/Ubuntu_Wazuh_AFTER_OpenVAS.pdf) |
| Technical case notes | [Documentation](docs/monitoring-and-hardening.md) |

## Skills demonstrated

Linux service administration, endpoint agent management, security monitoring infrastructure, service exposure review, vulnerability remediation and retesting, security documentation.

## Technical deep dive

The expanded case study documents the enrollment exposure, endpoint connectivity, SSH and TLS hardening, dashboard/indexer recovery, preserved historical data and outstanding package integrity issues. It distinguishes restored service availability from verified data recovery.

**[Detailed technical case study and troubleshooting](docs/technical-case-study.md)**

## Limitations

The captured agent status establishes connectivity at that point, not continuous alert ingestion or detection effectiveness. No dashboard event correlation, detection rule authoring or SOC incident response is claimed. The scan still contains findings. This is an academic case study, not a second independent deployment or production experience. PDF copies have a scanner-probe password marker removed.
