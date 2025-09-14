# Architecture

This project implements a multicloud, hybrid network spanning AWS, GCP, and on‑premises, secured with IPsec (AES‑256, IKEv2). Workloads run on EKS and GKE with a common CI/CD pipeline and cross-cloud failover strategies.

Key Design Choices
- Separation of concerns: per-cloud VPC/VNet with private subnets and NAT egress.
- Cross-cloud private connectivity via AWS Transit Gateway and GCP HA VPN/Cloud Router.
- Site-to-site IPsec tunnels from SonicWALL appliances for branch and data center connectivity.
- Kubernetes as the portability layer (EKS + GKE) with kustomize overlays.
- CI/CD with Jenkins, Docker build, SonarQube scan, and gated promotion to prod.
- Observability: SNMP exporter for network gear, Prometheus metrics, alerting, and health probes.

Mermaid: High-Level Topology
```mermaid
flowchart LR
  subgraph OnPrem[On‑Prem Data Center]
    FW[SonicWALL Firewall]
    LAN[Core LAN\nOSPF, VLANs]
    AD[AD/Group Policy]
  end

  subgraph Branches[5 Branch Sites]
    BFW1[SonicWALL]
    BFW2[SonicWALL]
    BFW3[SonicWALL]
    BFW4[SonicWALL]
    BFW5[SonicWALL]
  end

  subgraph AWS[AWS]
    VPC[(VPC: 10.10.0.0/16)]
    EKS[EKS Cluster]
    TGW[Transit Gateway]
    VGW[Site-to-Site VPN]
  end

  subgraph GCP[GCP]
    VPCG[(VPC: 10.20.0.0/16)]
    GKE[GKE Cluster]
    CRouter[Cloud Router]
    HAVPN[HA VPN]
  end

  FW <-- IPsec (AES-256, IKEv2) --> VGW
  FW <-- IPsec (AES-256, IKEv2) --> HAVPN
  BFW1 <-- IPsec --> FW
  BFW2 <-- IPsec --> FW
  BFW3 <-- IPsec --> FW
  BFW4 <-- IPsec --> FW
  BFW5 <-- IPsec --> FW

  TGW <-- Private VPN --> HAVPN
  VPC --- EKS
  VPCG --- GKE
  LAN <-- Static Routes --> FW
```

Mermaid: CI/CD Flow
```mermaid
sequenceDiagram
  participant Dev as Developer
  participant Git as GitHub
  participant CI as Jenkins
  participant SQ as SonarQube
  participant REG as Container Registry
  participant EKS as EKS
  participant GKE as GKE

  Dev->>Git: Push PR/Commit
  Git->>CI: Webhook triggers pipeline
  CI->>SQ: Static analysis and quality gate
  CI->>CI: Unit/Integration tests
  CI->>REG: Build + push Docker image
  CI->>EKS: Deploy to staging (AWS)
  CI->>GKE: Deploy to staging (GCP)
  CI->>CI: Blue/Green check & smoke tests
  CI->>EKS: Promote to prod
  CI->>GKE: Promote to prod
```

Networking Details
- AWS VPC: two AZs, private subnets for nodes, managed NAT for egress, public ALB for ingress where needed.
- GCP VPC: two subnets across regions or zones, Cloud NAT for egress, GCLB for ingress.
- Cross-cloud: AWS TGW establishes VPN to GCP HA VPN (dynamic routes via Cloud Router/BGP) to reduce egress via internet and centralize routing.
- On-prem: SonicWALL terminates IPsec tunnels to AWS VGW and GCP HA VPN; on-prem uses OSPF internally, static routes for cloud CIDRs toward the firewall; VLANs (with VTP where applicable) to segment environments.
- Branch: SonicWALLs build IPsec tunnels to HQ SonicWALL; policies allow traffic to cloud CIDRs via HQ.

Kubernetes
- Base manifests (`k8s/base`) + overlays (`k8s/overlays/{aws,gcp}`) for cloud-specific ingress annotations.
- HPA configured for CPU-based autoscaling; liveness/readiness probes ensure safe rollouts.

Security
- Principle of least privilege IAM for CI/CD and clusters; per-env service accounts.
- Ingress locked down by CIDR or WAF; network policies between services.
- Encrypted tunnels (AES-256, IKEv2); enforce strong proposals on both ends.

Failover Approach
- Health-check IPsec tunnels; if a primary route fails, automated script adjusts routes or DNS to shift traffic.
- App-level: multi-region/multi-cloud deploy enables traffic steering at DNS/ingress layers.

