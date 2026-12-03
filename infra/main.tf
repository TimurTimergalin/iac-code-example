data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

resource "yandex_vpc_network" "demo" {
  name      = "iac-demo"
  folder_id = var.folder_id
}

resource "yandex_vpc_subnet" "demo" {
  name           = "iac-demo-a"
  folder_id      = var.folder_id
  zone           = var.zone
  network_id     = yandex_vpc_network.demo.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

resource "yandex_vpc_security_group" "demo" {
  name       = "iac-demo"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.demo.id

  ingress {
    description    = "ssh"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "web"
    protocol       = "TCP"
    port           = 30080
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "egress"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_container_registry" "demo" {
  name      = "iac-demo"
  folder_id = var.folder_id
}

resource "yandex_compute_disk" "boot" {
  name      = "iac-demo-boot"
  folder_id = var.folder_id
  type      = "network-hdd"
  zone      = var.zone
  size      = 20
  image_id  = data.yandex_compute_image.ubuntu.id
}

resource "yandex_compute_instance" "demo" {
  name               = "iac-demo"
  folder_id          = var.folder_id
  platform_id        = "standard-v3"
  zone               = var.zone
  service_account_id = var.service_account_id

  labels = {
    demo = "gitops"
  }

  resources {
    cores         = 2
    memory        = 6
    core_fraction = 100
  }

  boot_disk {
    disk_id     = yandex_compute_disk.boot.id
    auto_delete = false
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.demo.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.demo.id]
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = templatefile("${path.module}/cloud-init.yaml.tftpl", { ssh_public_key = var.ssh_public_key })
  }
}
