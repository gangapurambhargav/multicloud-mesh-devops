window.topologyDiagram = `
flowchart TB
  subgraph OnPrem[On-Prem DC]
    direction TB
    SW[SonicWALL HQ\\nWAN: 203.0.113.10\\nLAN: 10.0.0.0/16\\nIPsec AES-256 IKEv2]
    AD[Windows Server\\nAD & Group Policy]
    DHCP[DHCP]
    NMS[SNMP Server/Alerting]
    VLAN10[VLAN10-APP\\n10.0.10.0/24]
    VLAN20[VLAN20-OPS\\n10.0.20.0/24]
    OSPF[OSPF Area 0]
    JENK[Jenkins]
    SQ[SonarQube]
    VLAN10 --- OSPF
    VLAN20 --- OSPF
  end

  subgraph Branches[Branch Sites]
    B1[SonicWALL Branch1\\nWAN: 198.51.100.11]
    B2[SonicWALL Branch2\\nWAN: 198.51.100.12]
    B3[SonicWALL Branch3\\nWAN: 198.51.100.13]
    B4[SonicWALL Branch4\\nWAN: 198.51.100.14]
    B5[SonicWALL Branch5\\nWAN: 198.51.100.15]
  end

  subgraph AWS[AWS us-east-1]
    direction TB
    VPC[(VPC aws-core\\n10.10.0.0/16)]
    IGW[Internet Gateway]
    NAT[AWS NAT]
    VGW[VPN Gateway]
    TGW[Transit Gateway]
    subgraph SubnetsAWS[Subnets]
      PUB1[public-a\\n10.10.11.0/24]
      PUB2[public-b\\n10.10.12.0/24]
      PRV1[private-a\\n10.10.1.0/24]
      PRV2[private-b\\n10.10.2.0/24]
    end
    EKS[EKS eks-core]
    NLB[NLB Ingress]
  end

  subgraph GCP[GCP us-central1]
    direction TB
    VPCG[(VPC gcp-core\\n10.20.0.0/16)]
    CNAT[Cloud NAT]
    CRouter[Cloud Router\\nASN 64514]
    HAVPN[HA VPN]
    subgraph SubnetsGCP[Subnets]
      GPRV1[subnet-a\\n10.20.1.0/24]
      GPRV2[subnet-b\\n10.20.2.0/24]
    end
    GKE[GKE gke-core]
    GLB[External LB]
  end

  B1 -- IPsec --> SW
  B2 -- IPsec --> SW
  B3 -- IPsec --> SW
  B4 -- IPsec --> SW
  B5 -- IPsec --> SW

  AD --- SW
  DHCP --- SW
  NMS --- SW
  JENK --- SW
  SQ --- SW

  SW -- IPsec IKEv2 --> VGW
  SW -- IPsec IKEv2 --> HAVPN

  TGW -- VPN/BGP 64512<->64514 --> HAVPN

  VPC --- IGW
  VPC --- NAT
  VPC --- SubnetsAWS
  PRV1 --- EKS
  PRV2 --- EKS
  PUB1 --- NLB
  PUB2 --- NLB

  VPCG --- CNAT
  VPCG --- CRouter
  VPCG --- SubnetsGCP
  GPRV1 --- GKE
  GPRV2 --- GKE
  GKE --- GLB
`;
