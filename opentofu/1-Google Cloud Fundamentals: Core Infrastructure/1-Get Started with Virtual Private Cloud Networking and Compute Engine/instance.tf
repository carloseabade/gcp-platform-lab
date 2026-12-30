resource "google_compute_instance" "vm_instance" {
  name         = "mynet-us-vm"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = google_compute_network.mynetwork.id
    access_config {
    }
  }
}

resource "google_compute_network" "mynetwork" {
  name                    = "mynetwork"
  auto_create_subnetworks = "true"
}

# resource "google_compute_firewall" "allow_custom" {
#   name          = "mynetwork-allow-custom"
#   network       = google_compute_network.mynetwork.name
#   direction     = "INGRESS"
#   source_ranges = [google_compute_network.mynetwork.gateway_ipv4]
#   priority      = 65534

#   allow {
#     protocol = "icmp"
#   }
# }

resource "google_compute_firewall" "allow_icmp" {
  name          = "mynetwork-allow-icmp"
  description   = "Allow ICMP from anywhere"
  network       = google_compute_network.mynetwork.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  priority      = 65534

  allow {
    protocol = "icmp"
  }
}

resource "google_compute_firewall" "allow_rdp" {
  name          = "mynetwork-allow-rdp"
  description   = "Allow RDP from anywhere"
  network       = google_compute_network.mynetwork.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  priority      = 65534

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }
}

resource "google_compute_firewall" "allow_ssh" {
  name          = "mynetwork-allow-ssh"
  description   = "Allow SSH from anywhere"
  network       = google_compute_network.mynetwork.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  priority      = 65534

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "allow_all_ingress" {
  name          = "mynetwork-allow-all-ingress"
  network       = google_compute_network.mynetwork.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  priority      = 65534

  allow {
    protocol = "all"
  }
}

resource "google_compute_firewall" "deny_all_egress" {
  name               = "mynetwork-deny-all-egress"
  network            = google_compute_network.mynetwork.name
  direction          = "EGRESS"
  destination_ranges = ["0.0.0.0/0"]
  priority           = 65534

  allow {
    protocol = "all"
  }
}

output "network_vpc_gateway" {
  value = google_compute_network.mynetwork.gateway_ipv4
}
