# Wazuh technical case study: endpoint connectivity and service hardening

**Ahmed Elsayed | Academic lab | October–November 2026**

This case study is part of the same five-VM cybersecurity project, not a separate deployment or production SOC role.

## Components and roles

| Component | Role / evidence |
| --- | --- |
| Ubuntu 24.04 LTS | Wazuh manager, indexer, dashboard and Filebeat |
| Windows Server 2022 | SRV2022, agent ID 002, Active in the captured manager listing |
| Windows 11 | WIN11-LAB, agent ID 003, Active in the captured manager listing |
| Kali Linux | Assessment host; agent ID 004 was listed as Never connected |
| Local manager entry | ID 000; not a third connected remote endpoint |

## Problem 1: Enrollment exposure

Baseline OpenVAS assessment identified an unauthenticated Wazuh enrollment service (CVSS 7.5, QoD 99%).

After endpoint onboarding, the enrollment service was disabled. Local service checks and remote Nmap evidence confirmed the enrollment port TCP 1515 was closed, while agent transport TCP 1514 remained open. The manager's agent list showed the two Windows endpoints Active at capture time. The subsequent OpenVAS report no longer contained the enrollment finding.

This mitigates the observed enrollment exposure, but is not a universal guarantee of security or long-term monitoring continuity.

## Problem 2: Host and transport security

Host checks showed weak SSH MAC variants and timestamp-related network exposure. Defensive configuration changes removed the weak MAC variants, disabled TCP timestamps and blocked ICMP timestamp requests with a persistent systemd-managed firewall rule. Follow-up validation found the weak MAC variants absent and three ICMP timestamp requests received no replies.

The dashboard TLS check found TLS 1.2 and 1.3 available, older SSL/TLS versions absent, and secure/HttpOnly cookie flags. CBC ciphers remained available and HSTS was missing. An unauthenticated request to the tested dashboard API endpoint returned HTTP 401.

## Problem 3: Reliability and recovery

The project encountered dashboard/indexer availability problems. The documented recovery work restored service operation; manager, indexer, dashboard and Filebeat were reported active after recovery. The prior indexer data directory was preserved rather than discarded.

The old event-data restoration was not demonstrated. Corrupt package metadata and a corrupted journal remained unresolved. The recommended next action was to preserve a VM backup and repair package metadata before updates. No successful backup/restore or full package repair is claimed.

## Before/after scanner evidence

| Severity | Baseline | Retest |
| --- | ---: | ---: |
| High | 3 | 2 |
| Medium | 4 | 4 |
| Low | 6 | 3 |
| Total (excluding logs) | 13 | 9 |

This is a reduction in reported finding counts, not an estimate of overall risk reduction. Residual SSH matches with low QoD require vendor-specific review.

## Operations and troubleshooting lessons

- Separate enrollment from ongoing agent communication when validating network exposure.
- Use service status, listening-port checks, remote service enumeration and manager-side agent state as complementary evidence.
- Preserve data before recovery and distinguish restored application availability from restored historical data.
- Review endpoint health, security updates, storage, backup and recovery readiness as ongoing operations; a recurring maintenance schedule was recommended, not verified.

## Evidence

- [Original agent-status screenshot](../screenshots/wazuh_enrollment_closed_and_agents_active.png)
- [Baseline OpenVAS report](../reports/Ubuntu_Wazuh_BEFORE_OpenVAS.pdf)
- [Retest OpenVAS report](../reports/Ubuntu_Wazuh_AFTER_OpenVAS.pdf)

The available artifacts support agent connectivity and infrastructure hardening. They do not demonstrate continuous log ingestion, dashboard event correlation, detection rule development or SOC incident response.
