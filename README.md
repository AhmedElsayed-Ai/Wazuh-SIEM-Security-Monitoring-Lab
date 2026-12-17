# Wazuh SIEM & Endpoint Security Monitoring Lab

**Ahmed Elsayed | triOS College — IT3B Cybersecurity Final Project | October–November 2026**

[Ahmed Elsayed — Personal Website & Technical Portfolio](https://ahmedelsayed-ai.github.io/AhmedElsayed-Ai/)

## Project overview

This project is the monitoring and service-recovery workstream of my five-VM enterprise cybersecurity academic lab. I configured and investigated a Wazuh environment on Ubuntu 24.04 LTS, verified Windows endpoint connectivity, dealt with indexer and dashboard availability problems, reduced unnecessary enrollment exposure, hardened host and transport settings, and retested the resulting configuration.

The principal challenge was balancing security with availability: closing an unnecessary enrollment service must not prevent already enrolled endpoints from communicating with the manager. Similarly, recovering the dashboard must not be confused with recovering all historical security events.

This case study represents academic hands-on experience, not a separate production deployment or professional SOC incident response assignment.

## Earlier security fundamentals exercise — March 2026

![Reconstructed March 2026 Wazuh baseline](assets/march-2026-baseline.svg)

A separate early exercise documented 482 CIS checks (124 passed, 349 failed, 9 not applicable; 26% displayed score), 12 FIM files, 7,611 registry entries and one Medium vulnerability result. These counts are not comparable with the later OpenVAS results.

[Early exercise evidence and assignment scope](docs/march-2026-security-fundamentals.md) · [Structured baseline data](evidence/march-2026-baseline.csv)

## Project navigation

- [Phase 1 — Monitoring infrastructure and endpoint setup](#phase-1--monitoring-infrastructure-and-endpoint-setup)
- [Phase 2 — Dashboard and indexer failure investigation](#phase-2--dashboard-and-indexer-failure-investigation)
- [Phase 3 — Endpoint connectivity and enrollment hardening](#phase-3--endpoint-connectivity-and-enrollment-hardening)
- [Phase 4 — Host, network and TLS hardening](#phase-4--host-network-and-tls-hardening)
- [Phase 5 — Vulnerability retesting and verification](#phase-5--vulnerability-retesting-and-verification)
- [Phase 6 — Final outcomes and operational lessons](#phase-6--final-outcomes-and-operational-lessons)
- [Technical case study](docs/technical-case-study.md)

## Phase 1 — Monitoring infrastructure and endpoint setup

### 1.1 Architecture

The Wazuh infrastructure was hosted in a student-controlled VMware NAT network. Ubuntu provided the central services; Windows Server 2022 and Windows 11 served as monitored endpoints. Kali Linux was used for authorized validation. Complete network isolation was not independently established.

```mermaid
flowchart LR
    W["Windows Server 2022 / SRV2022"] -->|"Agent communication TCP 1514"| M["Wazuh Manager"]
    C["Windows 11 / WIN11-LAB"] -->|"Agent communication TCP 1514"| M
    M --> F["Filebeat"]
    F --> I["Wazuh Indexer"]
    I --> D["Wazuh Dashboard / HTTPS 443"]
    K["Kali Linux assessment VM"] -. "Authorized network and security checks" .-> M
    K -. "HTTPS checks" .-> D
```

| Component | Role in the lab |
| --- | --- |
| Ubuntu 24.04 LTS (192.168.194.132) | Hosts the manager, indexer, dashboard and Filebeat |
| Windows Server 2022 (192.168.194.134) | Monitored Windows server, agent SRV2022 |
| Windows 11 (192.168.194.150) | Monitored Windows workstation, agent WIN11-LAB |
| Kali Linux (192.168.194.130) | Authorized assessment and independent validation |
| Fedora 44 | Separate Apache/SSH and Zeek monitoring target in the parent project |

### 1.2 Component responsibilities

The manager handles endpoint connections and central security processing; Filebeat forwards relevant data to the indexer; the indexer provides searchable storage; and the dashboard presents data through a web interface. I investigated their service dependencies as part of troubleshooting. This architectural description does not imply that continuous event ingestion or custom detection rules were independently verified.

| Port | Function | Final observed state |
| --- | --- | --- |
| TCP 22 | SSH administration | Open |
| TCP 443 | Dashboard HTTPS | Open |
| TCP 1514 | Ongoing Wazuh agent communication | Open |
| TCP 1515 | Agent enrollment | Closed after hardening |

## Phase 2 — Dashboard and indexer failure investigation

### 2.1 Initial symptom and diagnosis

During the lab, the Wazuh dashboard was not loading correctly. The investigation proceeded beyond browser connectivity and focused on the underlying indexer service. The original troubleshooting history recorded a startup failure with:

```text
CorruptIndexException: codec footer/header mismatch
/var/lib/wazuh-indexer/nodes/0/_state/_v6_1.liv
```

An indexer startup timeout was also recorded. A storage check during the investigation reported approximately 57 GB total capacity, 22 GB used and 33 GB free. These rounded values are the historical observation at that point, not proof that storage was never a factor. The logs pointed specifically to an index integrity problem. The precise underlying cause of the corruption was not established.

### 2.2 Preserve the prior data before recovery

The previous indexer data was moved aside into a saved directory rather than permanently deleted. The purpose was to retain the possibility of future recovery and avoid presenting a service restart as successful restoration of historical security events.

The troubleshooting history also recorded that the indexer's temporary directory was missing. That directory issue was addressed and the indexer subsequently reported Active.

**Result at this stage:** the indexer service could start, but service status alone was not sufficient to declare the application operational.

### 2.3 Diagnose the next failure — security initialization

A subsequent HTTP check reported:

```text
503 OpenSearch Security not initialized
```

The service was running, but its security layer was not yet initialized. The project history records successful execution of the Wazuh indexer security initialization script (`indexer-security-init.sh`).

A later check returned HTTP 401 instead of 503. This change distinguished an initialization failure from an authentication requirement. It did not, by itself, establish that the full dashboard workflow was operational.

### 2.4 Restore dashboard access and verify dependent services

The historical troubleshooting record shows that password recovery/reset subsequently enabled dashboard login. No credential values are published. The project documentation records the Wazuh manager, indexer, dashboard and Filebeat as active after recovery. Later manager-side output showed the Windows agents Active.

| Symptom / issue | Investigation or action | Observed outcome |
| --- | --- | --- |
| Dashboard unavailable / indexer timeout | Reviewed indexer startup and storage state | CorruptIndexException identified |
| Corrupted index state | Preserved previous indexer directory separately | Old data retained for possible future recovery |
| Missing indexer temporary directory | Addressed missing directory | Indexer reported Active |
| HTTP 503 — security not initialized | Initialized indexer security | Subsequent response was HTTP 401 |
| Dashboard login problem | Password recovery/reset | Dashboard login reported working |
| Endpoint health | Checked manager-side agent state | Two Windows agents listed Active |

The error-by-error sequence above is reconstructed from the original troubleshooting conversation and the final system documentation. It is not a copy of a continuous terminal transcript; not every intermediate command or screenshot was retained.

### 2.5 Remaining reliability issues

Corrupt Ubuntu package metadata (including libheif-related file-list errors) and a corrupted system journal remained unresolved. The saved indexer data was retained, but restoration of the historical event data was not demonstrated. A complete backup/restore test was not completed in the retained evidence.

The recommended next action was to preserve an independent VM backup, repair package metadata and investigate security updates before potentially disruptive maintenance. Those actions are recommendations, not completed recovery claims.

## Phase 3 — Endpoint connectivity and enrollment hardening

### 3.1 Verify endpoint status

The captured manager-side agent listing distinguished the local manager from remote agents:

| Agent ID | Name | Observed status |
| --- | --- | --- |
| 000 | Local manager | Local entry, not a remote endpoint |
| 002 | SRV2022 | Active |
| 003 | WIN11-LAB | Active |
| 004 | Kali | Never connected |

The two Windows agents are the remote endpoints verified as connected at the captured time. The Kali registration was not counted as a functioning monitored endpoint.

### 3.2 Identify enrollment exposure

The initial OpenVAS scan reported an unprotected OSSEC/Wazuh enrollment service, with **CVSS 7.5** and **QoD 99%**. This was a high-confidence scanner finding concerning TCP 1515.

The investigation distinguished the enrollment mechanism from established agent communication. Disabling enrollment was chosen for the lab after Windows endpoint onboarding, while preserving the agent transport required on TCP 1514.

### 3.3 Implement and verify the change

The Wazuh enrollment service (ossec-authd) was disabled in the manager configuration and the manager restarted. Local socket inspection showed the enrollment port was no longer listening; external Nmap validation confirmed TCP 1515 closed while TCP 1514 remained open.

The agent-control listing subsequently showed SRV2022 and WIN11-LAB Active. The original enrollment finding was absent from the follow-up OpenVAS report.

![Wazuh enrollment closed and Windows agents active](screenshots/wazuh_enrollment_closed_and_agents_active.png)

**Outcome:** reduced the observed enrollment exposure while retaining evidence of agent connectivity. This does not prove uninterrupted monitoring over time, or that every security event was delivered and indexed.

## Phase 4 — Host, network and TLS hardening

### 4.1 SSH configuration

The assessment identified weak 64-bit UMAC SSH MAC variants. The weak variants were removed from the accepted SSH algorithms and subsequent remote algorithm enumeration did not list them.

The scanner also produced version-based SSH CVE observations with low QoD. These were treated separately from the directly verified weak-algorithm finding. The installed Ubuntu OpenSSH package was recorded as 1:9.6p1-3ubuntu13.19, with a newer candidate noted in the original lab documentation. The vendor's patch/backport status required review rather than assuming that an upstream version string proved exploitability. Package integrity problems prevented an independently verified completed update cycle.

### 4.2 TCP and ICMP timestamp exposure

The local TCP timestamp setting was disabled. An inbound ICMP timestamp-request drop rule was implemented, and a systemd unit was enabled to reapply that rule.

The remote validation sent three ICMP timestamp requests and received zero replies. TCP 1514 remained reachable. The evidence supports the observed change, but the rule's persistence across an actual reboot was not independently verified.

### 4.3 HTTPS dashboard security

The testssl.sh 3.2.4 review of the dashboard observed:

| Control | Observation |
| --- | --- |
| TLS 1.2 / TLS 1.3 | Offered |
| SSLv2 / SSLv3 / TLS 1.0 / TLS 1.1 | Not offered |
| NULL, export, DES and 3DES cipher classes | Not offered |
| Cookie flags | Secure and HttpOnly observed |
| CBC ciphers | Still offered; policy review recommended |
| HSTS | Missing; deployment review recommended |

Certificate trust and exhaustive CVE coverage were not established by this limited audit.

On November 2, an unauthenticated request to a selected dashboard API endpoint returned HTTP 401 with an authentication-required response. This confirms rejection of that request, not comprehensive authentication or authorization assurance.

## Phase 5 — Vulnerability retesting and verification

### 5.1 Compare baseline and follow-up scans

The Ubuntu/Wazuh VM was assessed with OpenVAS before and after remediation. Counts below include all QoD levels and exclude informational/log entries.

| Severity | Baseline | Retest | Change |
| --- | ---: | ---: | ---: |
| High | 3 | 2 | -1 |
| Medium | 4 | 4 | 0 |
| Low | 6 | 3 | -3 |
| **Total** | **13** | **9** | **-4** |

**30.8% fewer non-log scanner findings** (4 / 13). This represents a change in scanner finding counts, not measured business-risk reduction.

![Ubuntu OpenVAS retest](screenshots/openvas_ubuntu_latest_report.png)

| Original evidence | File |
| --- | --- |
| Baseline OpenVAS PDF | [View report](reports/Ubuntu_Wazuh_BEFORE_OpenVAS.pdf) |
| Retest OpenVAS PDF | [View report](reports/Ubuntu_Wazuh_AFTER_OpenVAS.pdf) |

### 5.2 Investigate the reporting discrepancy

The default filtered task summary showed a 0.0 (Log) result, but a detailed report including all QoD levels showed 39 records: two high, four medium, three low and 30 informational. Some SSH matches had QoD 30–50%. I documented this discrepancy rather than treating the filtered summary as proof that all vulnerabilities had been resolved.

### 5.3 Verify remediation without breaking availability

| Check | Result | Evidence boundary |
| --- | --- | --- |
| Manager startup | Active after restart | Point-in-time service state |
| Enrollment TCP 1515 | Closed | Local and external validation |
| Agent transport TCP 1514 | Open | Reachability; not end-to-end log-delivery proof |
| Windows agents | Two Active | Manager-side screenshot |
| Enrollment scanner finding | Absent in retest | Before/after reports |
| Weak SSH MAC variants | Not seen in follow-up enumeration | Tested algorithm list |
| ICMP timestamp responses | 0 of 3 | Scoped remote test |
| Dashboard API | HTTP 401 without authentication | Tested endpoint only |
| Historical index data | Recovery not verified | Old data retained separately |

### 5.4 Service acceptance evidence from the original test logs

The newly reviewed logs independently corroborate TCP 1514 open, TCP 1515 closed, HTTP 401 authentication rejection and the scoped TLS protocol results. A non-empty TLS output logfile error is distinguished from endpoint failure; the separately dated test completed.

[Layered service acceptance and recovery boundaries](docs/service-acceptance.md) · [Parent project original-log evidence](https://github.com/AhmedElsayed-Ai/Enterprise-Cybersecurity-Assessment-Lab/blob/main/evidence/selected-validation-output.txt)

## Phase 6 — Final outcomes and operational lessons

The project produced a functioning monitoring service configuration at the documented verification points, two connected Windows endpoints, reduced enrollment exposure, independent network validation and before/after vulnerability evidence. It also exposed the operational importance of checking application dependencies rather than relying on a single service-status indicator.

The recovery work illustrates a structured troubleshooting progression: identify the symptom, inspect dependencies and logs, preserve data, recover service startup, address the next application error, verify authentication, and check dependent endpoints. A service can be available even when historical data recovery is incomplete; these are distinct outcomes.

Recommended ongoing operations include daily agent and dashboard health checks, review of authorized enrollment workflows, weekly patch and vulnerability review, monitoring disk and indexer health, preserving backups before maintenance, and documenting a restore test. These were proposed operations, not a verified recurring schedule.

## Skills demonstrated

- Linux service administration and systemd troubleshooting
- Wazuh manager, indexer, dashboard and Filebeat infrastructure
- Windows endpoint agent administration and connectivity validation
- Application dependency troubleshooting and recovery
- Network service exposure review and defensive configuration
- SSH, HTTPS/TLS and host hardening
- OpenVAS vulnerability assessment, remediation and evidence-based retesting
- Technical incident documentation and residual-risk communication

## Supporting documentation

- [Technical case study](docs/technical-case-study.md)
- [Monitoring and hardening notes](docs/monitoring-and-hardening.md)
- [Parent enterprise cybersecurity project](https://github.com/AhmedElsayed-Ai/Enterprise-Cybersecurity-Assessment-Lab)

## Configuration excerpts and verification scripts

The following files supplement the original reports and screenshots. Configuration excerpts reflect documented lab settings. The standalone scripts were assembled for the portfolio after the project; they are not original standalone scripts or newly executed tests. The historical outcomes remain supported by the project evidence, not by the existence of these scripts. Configuration excerpts are not complete deployment files.

| File | Provenance |
| --- | --- |
| [Wazuh enrollment configuration](configs/wazuh/enrollment-fragment.xml) | Documented ossec.conf excerpt |
| [Linux TCP timestamp configuration](configs/linux/99-disable-tcp-timestamps.conf) | Documented configuration excerpt |
| [Wazuh health review](scripts/wazuh-health-review.sh) | Reconstructed read-only verification aid |

## Scope and limitations

This is a focused case study within the same academic cybersecurity project. The available evidence supports service recovery, point-in-time agent connectivity and security hardening, but not continuous alert ingestion, event correlation, custom detection rules, SOC incident handling or restored historical event data. Residual scanner findings and operating-system integrity concerns remained. The PDF portfolio copies remove a scanner-probe password marker. No credentials are published.

## Published evidence index

[View every published PDF and PNG, with file sizes and integrity hashes](docs/published-evidence-index.md). The index links directly to the retained evidence files.

## Languages, tools and evidence status

**Languages and file formats:** Bash, XML configuration, Linux sysctl, CSV, SVG, Mermaid, Markdown.

Two PDF copies and two PNG screenshots from the autumn case are indexed; the March baseline is documented in CSV and a clearly labeled reconstructed SVG. The five-VM autumn environment and its overlapping PDFs are shared with the parent cybersecurity case, not counted twice.
