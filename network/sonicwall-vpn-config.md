# SonicWALL IPsec Configuration (Reference)

Goal
- Establish IKEv2 IPsec tunnels to AWS and GCP with AES-256 encryption and robust proposals.

Assumptions
- Firmware supports IKEv2, AES-256, SHA2, DH Group 14+.
- On-prem uses static routes to cloud CIDRs via SonicWALL.

Policy Overview
- Tunnel 1: SonicWALL <-> AWS Site-to-Site VPN (VGW/TGW attachment)
- Tunnel 2: SonicWALL <-> GCP HA VPN (Cloud Router/BGP-enabled)

IKE (Phase 1) Typical Settings
- Version: IKEv2
- Encryption: AES-256
- Integrity: SHA256
- DH Group: 14 or 19 (Elliptic Curve if supported)
- Lifetime: 28800s

IPsec (Phase 2) Typical Settings
- Protocol: ESP
- Encryption: AES-256-GCM (or AES-256 + SHA256)
- PFS: Group 14 or 19
- Lifetime: 3600s

Networks
- Local networks: on-prem CIDRs (e.g., 10.0.0.0/16)
- Remote networks (AWS): 10.10.0.0/16
- Remote networks (GCP): 10.20.0.0/16

Routing
- Add static routes for remote CIDRs via the respective tunnel interfaces.
- Prefer primary path (e.g., AWS) with lower metric; GCP as backup, or vice versa.

NAT/ACL
- Disable NAT for VPN subnets; add access rules permitting desired traffic.

Monitoring
- Enable DPD, keepalives, and log VPN events. Export SNMP to your NMS.

