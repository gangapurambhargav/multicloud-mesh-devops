locals {
  name = var.project_name
}

# VPC and subnets via official module (concise and battle-tested)
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = local.name
  cidr = var.vpc_cidr

  azs             = ["${var.region}a", "${var.region}b"]
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# EKS (skeleton) - fill cluster_version, node instance types, and IAM
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${local.name}-eks"
  cluster_version = "1.29"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    default = {
      desired_size = 2
      max_size     = 4
      min_size     = 2
      instance_types = ["t3.large"]
    }
  }
}

# Site-to-Site VPN (skeleton) - if using VGW, otherwise attach to TGW
resource "aws_customer_gateway" "onprem" {
  bgp_asn    = var.onprem_asn
  ip_address = var.onprem_public_ip
  type       = "ipsec.1"
  tags = { Name = "${local.name}-cgw" }
}

resource "aws_vpn_gateway" "this" {
  vpc_id = module.vpc.vpc_id
  tags   = { Name = "${local.name}-vgw" }
}

resource "aws_vpn_connection" "onprem" {
  customer_gateway_id = aws_customer_gateway.onprem.id
  vpn_gateway_id      = aws_vpn_gateway.this.id
  type                = "ipsec.1"
  static_routes_only  = true
  tags = { Name = "${local.name}-vpn-onprem" }
}

output "vpc_id" { value = module.vpc.vpc_id }
output "private_subnets" { value = module.vpc.private_subnets }
output "eks_cluster_name" { value = module.eks.cluster_name }

