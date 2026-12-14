# Monitoring and hardening notes

## Environment and evidence

The Ubuntu 24.04 virtual machine hosted Wazuh Manager, Indexer, Dashboard and Filebeat. The two Windows endpoints were listed as active in the captured agent control output. The lab used agent communication on TCP 1514 and the enrollment service on TCP 1515; the enrollment service was disabled after onboarding.

The manager was restarted and reported active; local socket inspection indicated enrollment was closed. The agent list still showed both Windows endpoints active. This supports a reduction in enrollment exposure without demonstrating long-term monitoring continuity. The baseline and retest OpenVAS reports provide independent scanner observations of the initial enrollment finding and its absence on retest. A separate later dashboard access check returned HTTP 401.

## Follow-up recommendations

Verify agent connectivity and event delivery regularly; review authorized enrollment procedures; validate remaining SSH scanner matches against vendor advisories; address the documented Ubuntu package/journal maintenance issues; and test patching and recovery procedures in the lab. These are recommendations rather than completed tasks.
