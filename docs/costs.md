# Cost Model and Optimizations

Assumptions (Monthly)
- Moderate traffic; egress within same region or via VPN where possible.
- 2 clusters (EKS + GKE), each initially with 2 on-demand nodes.
- 1 NAT per VPC, 1 public LB per cluster.
- 2 IPsec tunnels per cloud for HA.
- Prices are ballpark; always verify in your accounts and regions.

Initial Estimate (On-Demand, Always-On)
| Component | Qty | Unit | Est. $/mo | Notes |
|---|---:|---|---:|---|
| AWS EKS control plane | 1 | $0.10/h | 73 | EKS cluster fee |
| AWS worker nodes (t3.large) | 2 | ~$60 | 120 | on-demand |
| AWS NAT Gateway | 1 | ~$32 | 32 | excl. data processing |
| AWS LB (NLB/ALB) | 1 | ~$20 | 20 | low traffic |
| AWS VPN (VGW conn) | 2 | ~$36 | 72 | 2 tunnels |
| AWS TGW + attach | 1 | ~$36 | 36 | excl. data |
| AWS EBS (gp3 100GB) | 1 | ~$8 | 8 | |
| GCP worker nodes (e2-standard-4) | 2 | ~$97 | 194 | on-demand |
| GCP Cloud NAT | 1 | ~$32 | 32 | excl. data |
| GCP LB | 1 | ~$18 | 18 | low traffic |
| GCP HA VPN | 2 | ~$36 | 72 | 2 tunnels |
| GCP PD (100GB) | 1 | ~$4 | 4 | |
| CI (Jenkins VM) | 1 | ~$20 | 20 | always-on |
| SonarQube VM | 1 | ~$20 | 20 | always-on |
| Total |  |  | 744 | ≈ initial monthly |

Optimized Estimate (Autoscale, Spot/Preemptible, Consolidation)
Changes applied
- Reduce min nodes to 1 per cluster; enable Cluster Autoscaler/HPA.
- Use AWS Spot and GCP Preemptible for non-critical pools (~60–70% off).
- Consolidate CI + SonarQube onto a single small instance with schedules (off-hours).
- Right-size storage; switch non-critical to lower-cost classes.
- Keep single NAT per VPC; consolidate LBs where feasible.
- Prefer cross-cloud private routing to reduce public egress where possible.

| Component | Qty | Unit | Est. $/mo | Notes |
|---|---:|---|---:|---|
| AWS EKS control plane | 1 | $0.10/h | 73 | unchanged |
| AWS worker nodes (t3.large Spot) | 1 | ~$18 | 18 | 70% off |
| AWS NAT Gateway | 1 | ~$32 | 32 | |
| AWS LB (NLB/ALB) | 1 | ~$10 | 10 | tuned |
| AWS VPN (VGW conn) | 2 | ~$18 | 36 | fewer active tunnels |
| AWS TGW + attach | 1 | ~$20 | 20 | tuned |
| AWS EBS (gp3 50GB) | 1 | ~$4 | 4 | right-sized |
| GCP worker nodes (e2-standard-4 Preemptible) | 1 | ~$39 | 39 | ~60% off |
| GCP Cloud NAT | 1 | ~$20 | 20 | |
| GCP LB | 1 | ~$10 | 10 | tuned |
| GCP HA VPN | 2 | ~$18 | 36 | fewer active tunnels |
| GCP PD (50GB) | 1 | ~$2 | 2 | right-sized |
| CI + Sonar (1 VM, scheduled) | 1 | ~$10 | 10 | off-hours 50% |
| Total |  |  | 310 | ≈ optimized monthly |

Savings Summary
- Monthly: ~$744 → ~$310 (≈58% reduction)
- Annualized: ~$8,928 → ~$3,720 (≈$5,208 saved)

How These Optimizations Work
- Spot/Preemptible nodes for stateless services; keep a small on-demand pool for critical workloads.
- Scale-to-zero for non-prod namespaces using HPA and scheduled jobs.
- Consolidate CI infra and sleep it during off-hours; use ephemeral runners where possible.
- Right-size storage and retain policies; archive logs to cheaper tiers.
- Minimize cross-cloud egress by keeping data within the same cloud/region and using private VPN routes.
- Choose NLB/GCLB features that match traffic patterns; avoid over-provisioned L7 if L4 suffices.

Next Steps
- Replace unit prices with your region’s pricing and traffic assumptions.
- Add actual usage data from Cost Explorer and Cloud Billing to calibrate.

