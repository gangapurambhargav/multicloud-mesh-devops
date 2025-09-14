# Problem Statement & Solution Overview

## Project Statement
Build a secure, hybrid multicloud platform spanning AWS and GCP with on‑prem integration (SonicWALL), enabling portable Kubernetes workloads (EKS/GKE), CI/CD automation (Jenkins + SonarQube), private cross‑cloud routing, and zero‑downtime operations with health‑driven failover.

## Business Drivers
- Reliability: Survive a single‑cloud or region failure; active/active options.
- Velocity: Standardized CI/CD with quality gates and safe rollouts.
- Compliance: Keep AD/Group Policy and core services on‑prem while extending to cloud.
- Cost: Reduce spend with autoscaling, Spot/Preemptible, and egress minimization.

## Requirements
- Encrypted site‑to‑site IPsec (AES‑256, IKEv2) to AWS and GCP.
- Private subnets for nodes; controlled north‑south ingress; NAT egress.
- Common runtime on Kubernetes with per‑cloud overlays.
- Pipeline: build, scan, test, deploy, promote; observable health and rollbacks.

## Architecture (at a glance)
- On‑prem: SonicWALL, AD/GPO, VLANs/OSPF, SNMP, Jenkins, SonarQube.
- AWS: VPC (10.10.0.0/16), EKS, NAT, NLB, VGW, optional TGW.
- GCP: VPC (10.20.0.0/16), GKE, Cloud NAT, GLB, HA VPN + Cloud Router (BGP).
- Cross‑cloud: TGW ↔ HA VPN with BGP for private routing; DNS and scripted failover.

See diagram: `multicloud-ipsec-devops/docs/diagrams/topology.png`

## Why This Approach
- Kubernetes (EKS/GKE): Portability and uniform operations across clouds and on‑prem.
- Jenkins + SonarQube: Self‑hosted control, custom agents, predictable quality gates.
- SonicWALL IPsec: Reuse enterprise firewall skills; strong crypto and routing control.
- TGW↔HA VPN (BGP): Private cross‑cloud paths to reduce egress and improve security.

## Alternatives Considered (and why not)
- ECS/Cloud Run: Simpler, but single‑cloud and less network policy/service‑mesh depth.
- GitHub Actions only: Great SaaS CI, but less control for hybrid/on‑prem constraints.
- SD‑WAN: Powerful, but higher recurring cost and vendor lock‑in for this footprint.
- DNS‑only failover: Easy, but not private and slower/less deterministic.

## Cost Optimization
- Autoscaling: HPA + Cluster Autoscaler to scale down off‑peak.
- Compute mix: Spot (AWS)/Preemptible (GCP) for stateless services; tiny on‑demand pool for critical.
- Consolidation: Single NAT per VPC, minimal LBs, combined CI/Sonar VM with off‑hours schedules.
- Right‑sizing: Smaller nodes/disks, short log retention, cold storage tiers.
- Data locality: Keep data in‑cloud to avoid public egress; use private cross‑cloud BGP.

Initial vs Optimized (monthly, ballpark)
- Initial ≈ $744 → Optimized ≈ $310 (≈58% saved). Details: `docs/costs.md`.

## Risks If Not Implemented
- Single‑cloud outage leads to downtime; manual failover is slow and error‑prone.
- Slower delivery and quality drift without automated pipelines and gates.
- Higher egress/infra cost from ad‑hoc traffic and over‑provisioning.

## Outcomes (what to showcase)
- Cross‑cloud high availability and hybrid connectivity proven.
- CI/CD with quality gates and blue/green checks; faster, safer releases.
- Cost controls with autoscaling and discounted compute.

## How to Demo
- Terraform: `terraform/aws`, `terraform/gcp` (fill vars, plan/apply)
- App + K8s: `k8s/base` and `k8s/overlays/{aws,gcp}`
- Pipeline: `ci/Jenkinsfile`
- Monitoring/Failover: `monitoring/`, `scripts/failover.sh`
