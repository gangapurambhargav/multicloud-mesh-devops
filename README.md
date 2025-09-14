# Multicloud IPsec DevOps (AWS + GCP + On‑Prem)

This project implements a production-minded multicloud setup spanning AWS and GCP with secure IPsec connectivity to an on‑premises data center and 5 branch sites (SonicWALL). It demonstrates end‑to‑end DevOps with containerized workloads, Kubernetes (EKS + GKE), Jenkins CI/CD, SonarQube quality gates, and SNMP-based monitoring with automated failover.

What We Deployed
- AWS: VPC (private subnets, NAT), EKS, Site‑to‑Site VPN (VGW), optional TGW, NLB ingress.
- GCP: VPC (private subnets, Cloud NAT), GKE private cluster, HA VPN + Cloud Router, External LB.
- On‑prem: SonicWALL firewall with IPsec (AES‑256, IKEv2), static routes, NAT/ACLs; core LAN using OSPF, VTP, VLAN segmentation; AD/Group Policy on Windows Server.
- Branches: 5 SonicWALL sites in hub‑and‑spoke to HQ, permitted to reach cloud CIDRs.
- CI/CD: Jenkins pipelines integrating Docker and Kubernetes with SonarQube gates.
- App: Minimal Flask service deployed to both clusters with HPA and blue/green checks.
- Monitoring: SNMP exporter for SonicWALL and network devices; health checks + failover scripts.

Why We’re Using This Architecture
- Reliability: Active/active deployment across EKS and GKE with automated promotion and health‑guarded rollouts.
- Security: Encrypted IPsec tunnels, private subnets, least‑privilege IAM, and network policies.
- Portability: Kubernetes as a common runtime with kustomize overlays per cloud.
- Control: Jenkins + SonarQube enable consistent quality and predictable releases.
- Hybrid reality: Integrates on‑prem (AD/Group Policy, existing VLAN/OSPF networks) with cloud.

How We’re Saving Money
- Autoscaling: HPA and Cluster Autoscaler reduce nodes during low demand.
- Discounted compute: AWS Spot and GCP Preemptible nodes for stateless services.
- Consolidation: Minimal NAT/LB footprint and shared CI infrastructure with off‑hours schedules.
- Right‑sizing: Storage, nodes, and LBs tuned to workload; logs archived to cheaper tiers.
- Egress reduction: Private cross‑cloud routing (TGW ↔ HA VPN) to avoid public egress where possible.

Architecture Diagram (Mermaid)
```mermaid
flowchart LR
  subgraph Branches[5 Branch Sites]
    B1[SonicWALL Branch 1]
    B2[SonicWALL Branch 2]
    B3[SonicWALL Branch 3]
    B4[SonicWALL Branch 4]
    B5[SonicWALL Branch 5]
  end

  subgraph OnPrem[On‑Prem DC]
    SW[SonicWALL HQ\nIPsec AES-256 IKEv2]
    AD[Windows Server\nAD & Group Policy]
    LAN[Core LAN\nOSPF, VTP, VLANs]
    NMS[SNMP Server / Alerting]
    JENK[Jenkins]
    SQ[SonarQube]
  end

  subgraph AWS[AWS]
    VPC[(VPC 10.10.0.0/16)]
    PUB1[Public 10.10.11.0/24]
    PUB2[Public 10.10.12.0/24]
    PRV1[Private 10.10.1.0/24]
    PRV2[Private 10.10.2.0/24]
    NAT[AWS NAT]
    EKS[EKS Cluster]
    NLB[NLB Ingress]
    VGW[Site‑to‑Site VPN]
    TGW[Transit Gateway]
  end

  subgraph GCP[GCP]
    VPCG[(VPC 10.20.0.0/16)]
    GPRV1[Subnet 10.20.1.0/24]
    GPRV2[Subnet 10.20.2.0/24]
    CNAT[Cloud NAT]
    GKE[GKE Private Cluster]
    GLB[External LB]
    HAVPN[HA VPN]
    CRouter[Cloud Router]
  end

  %% On‑prem and branches
  B1 --> SW
  B2 --> SW
  B3 --> SW
  B4 --> SW
  B5 --> SW
  AD --- LAN
  NMS --- LAN
  JENK --- LAN
  SQ --- LAN
  LAN --- SW

  %% VPN tunnels
  SW <-- IPsec --> VGW
  SW <-- IPsec --> HAVPN
  TGW <-- Private VPN/BGP --> HAVPN

  %% Cloud internals
  VPC --- EKS
  VPC --- NAT
  EKS --- NLB
  VPCG --- GKE
  VPCG --- CNAT
  GKE --- GLB
```

Repository Structure
- `docs/` — Extra details (architecture, diagrams, costs)
- `terraform/aws/` — AWS VPC, EKS, TGW, Site‑to‑Site VPN (stubs)
- `terraform/gcp/` — GCP VPC, GKE, HA VPN, Cloud Router (stubs)
- `k8s/base/` — Base manifests for the demo app (kustomize‑ready)
- `k8s/overlays/{aws,gcp}/` — Cloud‑specific service and ingress settings
- `ci/` — Jenkins declarative pipeline
- `docker/app/` — Minimal demo service container
- `monitoring/` — SNMP exporter config and failover scripts
- `network/` — SonicWALL and Linux strongSwan examples

Quick Links
- Problem Statement: `multicloud-ipsec-devops/PROBLEM_STATEMENT.md`
- Architecture Diagram (PNG): `multicloud-ipsec-devops/docs/diagrams/topology.png`
- Diagram Viewer (HTML): `multicloud-ipsec-devops/docs/diagrams/index.html`

Quick Start
1) Customize `terraform/aws` and `terraform/gcp` variables; `terraform plan/apply` per cloud.
2) Build/push the demo image with Jenkins or locally.
3) Deploy via kustomize overlays to EKS and GKE.
4) Configure SonicWALL IPsec using `network/sonicwall-vpn-config.md`.
5) Enable SNMP monitoring and optional automated failover.

Costs and Optimizations
- See `docs/costs.md` for initial vs optimized costs, assumptions, and savings.

Notes
- Replace placeholders (IPs, ASNs, domains, registry org). Harden IAM and policies per your environment.

Costs at a Glance
- Initial: ≈ $744/mo (on‑demand nodes, full‑time CI/Sonar, standard LBs/NAT/VPN/TGW)
- Optimized: ≈ $310/mo (autoscaling, Spot/Preemptible, consolidated infra, right‑sizing)
- See `docs/costs.md` for the detailed breakdown and optimization tactics.
