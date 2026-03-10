vm_name   = "dev-vm-01"
cores     = 2
memory    = 4
disk_size = 50
disk_type = "network-hdd"

subnet_id = "e9bk8seugvv4qf09cli2"  # Ваш реальный ID
ssh_key   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIgK0Jv8GiyXQC/EAK6ld2cW2CP3Xom2fpp02ZGRyAdj ivancov.a.e@yandex.ru"  # Ваш реальный ключ

zone         = "ru-central1-a"
image_family = "ubuntu-2004-lts"
platform_id  = "standard-v2"
preemptible  = true
nat          = true

labels = {
  environment = "dev"
  project     = "future-pro-2-0"
  managed_by  = "terraform"
}