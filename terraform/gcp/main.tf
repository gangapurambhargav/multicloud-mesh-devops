locals {
  name = "mc-ipsec"
}

resource "google_compute_network" "vpc" {
  name                    = "${local.name}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnets" {
  for_each               = toset(var.subnet_cidrs)
  name                   = replace(each.value, "/[./]/", "-")
  ip_cidr_range          = each.value
  region                 = var.region
  network                = google_compute_network.vpc.id
  private_ip_google_access = true
}

# Cloud NAT is recommended for egress from private GKE nodes
resource "google_compute_router" "nat_router" {
  name    = "${local.name}-nat-router"
  region  = var.region
  network = google_compute_network.vpc.self_link
}

resource "google_compute_router_nat" "nat" {
  name                               = "${local.name}-nat"
  router                             = google_compute_router.nat_router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# GKE (skeleton) - use official module in production
module "gke" {
  source                     = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version                    = "~> 33.0"
  project_id                 = var.project_id
  name                       = "${local.name}-gke"
  region                     = var.region
  network                    = google_compute_network.vpc.name
  subnetwork                 = values(google_compute_subnetwork.subnets)[0].name
  ip_range_pods              = null
  ip_range_services          = null
  enable_private_endpoint    = false
  enable_private_nodes       = true
  master_ipv4_cidr_block     = "172.16.0.0/28"
  node_pools = [
    {
      name         = "default"
      machine_type = "e2-standard-4"
      min_count    = 1
      max_count    = 3
      local_ssd_count = 0
      disk_size_gb = 50
    }
  ]
}

# HA VPN (skeleton). In production, pair tunnels and use Cloud Router for dynamic routes.
resource "google_compute_ha_vpn_gateway" "vpn" {
  name    = "${local.name}-ha-vpn"
  network = google_compute_network.vpc.id
  region  = var.region
}

output "vpc_name" { value = google_compute_network.vpc.name }
output "gke_name" { value = module.gke.name }

