# Monitoring & Failover

Components
- SNMP exporter: scrapes SonicWALL and other network devices for link/tunnel metrics.
- Prometheus/Alertmanager (add your stack): alerts on tunnel/latency/packet loss.
- Failover script: on alert, run `scripts/failover.sh` to flip routes/DNS.

Usage
- Replace SNMP community and targets in `snmp-exporter.yml`.
- Wire exporter into your Prometheus with scrape config.
- Tune alerts for VPN status and egress cost anomalies.

