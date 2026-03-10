# Инструкция по проверке работы модуля Terraform

## Предварительная подготовка

### 1. Установка необходимых инструментов

```bash
# Проверка установки Terraform
terraform version

# Если Terraform не установлен, установите его:

# Linux
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

### 2. Настройка Yandex Cloud

```bash
# Установка Yandex Cloud CLI (если еще не установлен)
curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash

# Перезапустите терминал или выполните:
exec -l $SHELL

# Инициализация YC CLI
yc init

# Получение OAuth токена (откроется браузер)
yc config list
```

```powershell

#Windows
Write-Host ('Download ya cli')
iex (New-Object System.Net.WebClient).DownloadString('https://storage.yandexcloud.net/yandexcloud-yc/install.ps1')

Write-Host ($ENV:UserProfile+'\yandex-cloud\bin')

# Инициализация YC CLI
yc init

# Получение OAuth токена (откроется браузер)
yc config list
```

### 3. Создание необходимых ресурсов в Yandex Cloud

```bash
# Создание сети (если еще нет)
yc vpc network create --name test-network --description "Test network for Terraform"

# Создание подсети
yc vpc subnet create \
  --name test-subnet \
  --network-name test-network \
  --zone ru-central1-a \
  --range 10.128.0.0/24

# Сохраните ID подсети - он понадобится для конфигурации
yc vpc subnet list
```

### 4. Подготовка SSH ключа

```bash
# Генерация SSH ключа (если еще нет)
ssh-keygen -t rsa -b 4096 -C "your_email@example.com" -f ~/.ssh/yc_terraform

# Просмотр публичного ключа
cat ~/.ssh/yc_terraform.pub
```

### 5. Настройка переменных окружения

```bash
# Получение необходимых ID
yc config list

# Установка переменных окружения
export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

# Проверка
echo $YC_TOKEN
echo $YC_CLOUD_ID
echo $YC_FOLDER_ID
```

```powershell

# Получение необходимых ID
yc config list

# Установка переменных окружения
$env:YC_TOKEN="y0__xDP9r..."
$env:YC_CLOUD_ID="b1go529b..."
$env:YC_FOLDER_ID="b1gsavnj..."

# Проверка
Write-Host ($ENV:YC_TOKEN)  
Write-Host ($ENV:YC_CLOUD_ID)  
Write-Host ($ENV:YC_FOLDER_ID)  
```

## Проверка синтаксиса и валидации

### 1. Проверка форматирования кода

```bash
# Переход в корневую директорию проекта
cd task1

# Проверка форматирования всех файлов
terraform fmt -check -recursive

# Автоматическое форматирование (если нужно)
terraform fmt -recursive
```

### 2. Валидация модуля

```bash
# Валидация модуля vm
cd modules/vm
terraform init
terraform validate

# Должно вывести: Success! The configuration is valid.
```

## Тестирование DEV окружения

### 1. Редактирование конфигурации

```bash
cd ../../envs/dev

# Откройте dev.tfvars и замените:
# - subnet_id на реальный ID вашей подсети
# - ssh_key на ваш публичный SSH ключ
```

Пример правильного [`dev.tfvars`](task1/envs/dev/dev.tfvars:1):
```hcl
vm_name   = "dev-vm-01"
cores     = 2
memory    = 4
disk_size = 50
disk_type = "network-hdd"

subnet_id = "e9bk8seug..."  # Ваш реальный ID
ssh_key   = "ssh-ed25519 AAAAC3N... ivancov.a.e@yandex.ru"  # Ваш реальный ключ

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
```

### 2. Инициализация Terraform

```bash
# Инициализация (загрузка провайдеров)
terraform init

# Вывод должен содержать:
# Terraform has been successfully initialized!
```

### 3. Проверка плана

```Powershell
# Создание плана выполнения
terraform plan -var-file=dev.tfvars

# Проверьте вывод:
# - Должно быть создано 2 ресурса (VM + Disk)
# - Проверьте параметры ресурсов
# - Убедитесь, что нет ошибок

```
```Powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> terraform plan -var-file="dev.tfvars"   
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "dev-vm-01"
          + "environment" = "dev"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "dev-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 50
      + status      = (known after apply)
      + type        = "network-hdd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "dev"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3Nz... ivancov.a.e@yandex.ru"
        }
      + name                      = "dev-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v2"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 2
          + memory        = 4
        }

      + scheduling_policy {
          + preemptible = true
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + disk_name   = "dev-vm-01-disk"
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)
  + vm_name     = "dev-vm-01"

───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 

Note: You didn't use the -out option to save this plan, so Terraform can't guarantee to take exactly these actions if you run "terraform apply" now.
```


### 4. Применение конфигурации (опционально)

⚠️ **ВНИМАНИЕ**: Это создаст реальные ресурсы в облаке, за которые будет взиматься плата!

```bash
# Применение конфигурации
terraform apply -var-file=dev.tfvars

# Введите 'yes' для подтверждения

# После успешного создания вы увидите outputs:
#Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
#
#Outputs:
#
#disk_id = "fhm38aduhvl2obq79d3e"
#disk_name = "dev-vm-01-disk"
#external_ip = "93.77.179.212"
#internal_ip = "10.128.0.14"
#vm_id = "fhmk7nk7phhmhk69egb6"
#vm_name = "dev-vm-01"
```

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> terraform apply -var-file="dev.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 1s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "dev-vm-01"
          + "environment" = "dev"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "dev-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 50
      + status      = (known after apply)
      + type        = "network-hdd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "dev"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3Nza... ivancov.a.e@yandex.ru"
        }
      + name                      = "dev-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v2"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 2
          + memory        = 4
        }

      + scheduling_policy {
          + preemptible = true
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + disk_name   = "dev-vm-01-disk"
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)
  + vm_name     = "dev-vm-01"

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Still creating... [00m10s elapsed]
module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Still creating... [00m10s elapsed]
module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Still creating... [00m10s elapsed]
module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Still creating... [00m10s elapsed]
module.vm.yandex_compute_disk.additional_disk: Creation complete after 11s [id=fhm38aduhvl2obq79d3e]
module.vm.yandex_compute_instance.vm: Creating...
module.vm.yandex_compute_instance.vm: Still creating... [00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m30s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m40s elapsed]
module.vm.yandex_compute_instance.vm: Creation complete after 43s [id=fhmk7nk7phhmhk69egb6]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

disk_id = "fhm38aduhvl2obq79d3e"
disk_name = "dev-vm-01-disk"
external_ip = "93.77.179.212"
internal_ip = "10.128.0.14"
vm_id = "fhmk7nk7phhmhk69egb6"
vm_name = "dev-vm-01"
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev>
```

### 5. Проверка созданных ресурсов

```bash
# Просмотр созданных ВМ
yc compute instance list

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> yc compute instance list
+----------------------+-----------+---------------+---------+---------------+-------------+
|          ID          |   NAME    |    ZONE ID    | STATUS  |  EXTERNAL IP  | INTERNAL IP |
+----------------------+-----------+---------------+---------+---------------+-------------+
| fhmk7nk7phhmhk69egb6 | dev-vm-01 | ru-central1-a | RUNNING | 93.77.179.212 | 10.128.0.14 |
+----------------------+-----------+---------------+---------+---------------+-------------+
```

# Просмотр дисков
yc compute disk list

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> yc compute disk list    
+----------------------+----------------+-------------+---------------+--------+----------------------+-----------------+-------------+
|          ID          |      NAME      |    SIZE     |     ZONE      | STATUS |     INSTANCE IDS     | PLACEMENT GROUP | DESCRIPTION |
+----------------------+----------------+-------------+---------------+--------+----------------------+-----------------+-------------+
| fhm38aduhvl2obq79d3e | dev-vm-01-disk | 53687091200 | ru-central1-a | READY  | fhmk7nk7phhmhk69egb6 |                 |             |
| fhmhavq880au2m3g5khn |                | 21474836480 | ru-central1-a | READY  | fhmk7nk7phhmhk69egb6 |                 |             |
+----------------------+----------------+-------------+---------------+--------+----------------------+-----------------+-------------+
```

# Подключение к ВМ по SSH
ssh -i ~/.ssh/yc_terraform ubuntu@<external_ip>

# Проверка подключенного диска
lsblk
```

### 6. Удаление ресурсов

```powershell
# Удаление всех созданных ресурсов
terraform destroy -var-file="dev.tfvars"

# Введите 'yes' для подтверждения
```

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> terraform destroy -var-file="dev.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.yandex_compute_disk.additional_disk: Refreshing state... [id=fhm38aduhvl2obq79d3e]
module.vm.data.yandex_compute_image.os_image: Read complete after 1s [id=fd8vn6ra61c01hq58q75]
module.vm.yandex_compute_instance.vm: Refreshing state... [id=fhmk7nk7phhmhk69egb6]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  - destroy

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be destroyed
  - resource "yandex_compute_disk" "additional_disk" {
      - block_size  = 4096 -> null
      - created_at  = "2026-03-09T16:22:53Z" -> null
      - folder_id   = "b1gsavnjjb296b6r5ed2" -> null
      - id          = "fhm38aduhvl2obq79d3e" -> null
      - labels      = {
          - "attached_to" = "dev-vm-01"
          - "environment" = "dev"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - name        = "dev-vm-01-disk" -> null
      - product_ids = [] -> null
      - size        = 50 -> null
      - status      = "ready" -> null
      - type        = "network-hdd" -> null
      - zone        = "ru-central1-a" -> null
        # (3 unchanged attributes hidden)

      - disk_placement_policy {
            # (1 unchanged attribute hidden)
        }

      - hardware_generation {
          - legacy_features {
              - pci_topology = "PCI_TOPOLOGY_V1" -> null
            }
        }
    }

  # module.vm.yandex_compute_instance.vm will be destroyed
  - resource "yandex_compute_instance" "vm" {
      - created_at                = "2026-03-09T16:23:04Z" -> null
      - folder_id                 = "b1gsavnjjb296b6r5ed2" -> null
      - fqdn                      = "fhmk7nk7phhmhk69egb6.auto.internal" -> null
      - hardware_generation       = [
          - {
              - generation2_features = []
              - legacy_features      = [
                  - {
                      - pci_topology = "PCI_TOPOLOGY_V2"
                    },
                ]
            },
        ] -> null
      - id                        = "fhmk7nk7phhmhk69egb6" -> null
      - labels                    = {
          - "environment" = "dev"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - metadata                  = {
          - "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3NzaC1... ivancov.a.e@yandex.ru"
        } -> null
      - name                      = "dev-vm-01" -> null
      - network_acceleration_type = "standard" -> null
      - platform_id               = "standard-v2" -> null
      - status                    = "running" -> null
      - zone                      = "ru-central1-a" -> null
        # (5 unchanged attributes hidden)

      - boot_disk {
          - auto_delete = true -> null
          - device_name = "fhmhavq880au2m3g5khn" -> null
          - disk_id     = "fhmhavq880au2m3g5khn" -> null
          - mode        = "READ_WRITE" -> null

          - initialize_params {
              - block_size  = 4096 -> null
              - image_id    = "fd8vn6ra61c01hq58q75" -> null
                name        = null
              - size        = 20 -> null
              - type        = "network-hdd" -> null
                # (3 unchanged attributes hidden)
            }
        }

      - metadata_options {
          - aws_v1_http_endpoint = 1 -> null
          - aws_v1_http_token    = 2 -> null
          - gce_http_endpoint    = 1 -> null
          - gce_http_token       = 1 -> null
        }

      - network_interface {
          - index              = 0 -> null
          - ip_address         = "10.128.0.14" -> null
          - ipv4               = true -> null
          - ipv6               = false -> null
          - mac_address        = "d0:0d:14:3d:e8:7c" -> null
          - nat                = true -> null
          - nat_ip_address     = "93.77.179.212" -> null
          - nat_ip_version     = "IPV4" -> null
          - security_group_ids = [] -> null
          - subnet_id          = "e9bk8seugvv4qf09cli2" -> null
            # (1 unchanged attribute hidden)
        }

      - placement_policy {
          - host_affinity_rules       = [] -> null
          - placement_group_partition = 0 -> null
            # (1 unchanged attribute hidden)
        }

      - resources {
          - core_fraction = 100 -> null
          - cores         = 2 -> null
          - gpus          = 0 -> null
          - memory        = 4 -> null
        }

      - scheduling_policy {
          - preemptible = true -> null
        }

      - secondary_disk {
          - auto_delete = false -> null
          - device_name = "fhm38aduhvl2obq79d3e" -> null
          - disk_id     = "fhm38aduhvl2obq79d3e" -> null
          - mode        = "READ_WRITE" -> null
        }
    }

Plan: 0 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  - disk_id     = "fhm38aduhvl2obq79d3e" -> null
  - disk_name   = "dev-vm-01-disk" -> null
  - external_ip = "93.77.179.212" -> null
  - internal_ip = "10.128.0.14" -> null
  - vm_id       = "fhmk7nk7phhmhk69egb6" -> null
  - vm_name     = "dev-vm-01" -> null

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

module.vm.yandex_compute_instance.vm: Destroying... [id=fhmk7nk7phhmhk69egb6]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmk7nk7phhmhk69egb6, 00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmk7nk7phhmhk69egb6, 00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmk7nk7phhmhk69egb6, 00m30s elapsed]
module.vm.yandex_compute_instance.vm: Destruction complete after 37s
module.vm.yandex_compute_disk.additional_disk: Destroying... [id=fhm38aduhvl2obq79d3e]
module.vm.yandex_compute_disk.additional_disk: Destruction complete after 8s

Destroy complete! Resources: 2 destroyed.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\dev> 
```

## Тестирование STAGE окружения

```bash
cd ../stage

# 1. Редактирование stage.tfvars
# stage.tfvars

# 2. Инициализация
terraform init

# 3. Проверка плана
terraform plan -var-file=stage.tfvars

# 4. Применение (опционально)
terraform apply -var-file=stage.tfvars

# 5. Удаление
terraform destroy -var-file=stage.tfvars
```

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs> cd .\stage\
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage> terraform init
Initializing the backend...
Initializing modules...
- vm in ..\..\modules\vm
Initializing provider plugins...
- Finding yandex-cloud/yandex versions matching ">= 0.100.0"...
- Installing yandex-cloud/yandex v0.191.0...
- Installed yandex-cloud/yandex v0.191.0 (unauthenticated)
Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

╷
│ Warning: Incomplete lock file information for providers
│
│ Due to your customized provider installation methods, Terraform was forced to calculate lock file checksums locally for the following providers:
│   - yandex-cloud/yandex
│
│ The current .terraform.lock.hcl file only includes checksums for windows_amd64, so Terraform running on another platform will fail to install these providers.
│
│ To calculate additional checksums for another platform, run:
│   terraform providers lock -platform=linux_amd64
│ (where linux_amd64 is the platform to generate)
╵
Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage> terraform plan -var-file="stage.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "stage-vm-01"
          + "environment" = "stage"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "stage-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 100
      + status      = (known after apply)
      + type        = "network-ssd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "stage"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3NzaC... ivancov.a.e@yandex.ru"
        }
      + name                      = "stage-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v2"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 4
          + memory        = 8
        }

      + scheduling_policy {
          + preemptible = false
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + disk_name   = "stage-vm-01-disk"
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)
  + vm_name     = "stage-vm-01"

───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 

Note: You didn't use the -out option to save this plan, so Terraform can't guarantee to take exactly these actions if you run "terraform apply" now.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage> terraform apply -var-file="stage.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "stage-vm-01"
          + "environment" = "stage"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "stage-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 100
      + status      = (known after apply)
      + type        = "network-ssd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "stage"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3NzaC... ivancov.a.e@yandex.ru"
        }
      + name                      = "stage-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v2"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 4
          + memory        = 8
        }

      + scheduling_policy {
          + preemptible = false
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + disk_name   = "stage-vm-01-disk"
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)
  + vm_name     = "stage-vm-01"

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Creation complete after 5s [id=fhmkrftvtrs2b84n6tc8]
module.vm.yandex_compute_instance.vm: Creating...
module.vm.yandex_compute_instance.vm: Still creating... [00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m30s elapsed]
module.vm.yandex_compute_instance.vm: Creation complete after 38s [id=fhmv5f7jlkobp7gkg7co]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

disk_id = "fhmkrftvtrs2b84n6tc8"
disk_name = "stage-vm-01-disk"
external_ip = "89.169.153.43"
internal_ip = "10.128.0.5"
vm_id = "fhmv5f7jlkobp7gkg7co"
vm_name = "stage-vm-01"
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage>

PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage> terraform destroy -var-file="stage.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.yandex_compute_disk.additional_disk: Refreshing state... [id=fhmkrftvtrs2b84n6tc8]
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]
module.vm.yandex_compute_instance.vm: Refreshing state... [id=fhmv5f7jlkobp7gkg7co]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  - destroy

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be destroyed
  - resource "yandex_compute_disk" "additional_disk" {
      - block_size  = 4096 -> null
      - created_at  = "2026-03-09T20:10:22Z" -> null
      - folder_id   = "b1gsavnjjb296b6r5ed2" -> null
      - id          = "fhmkrftvtrs2b84n6tc8" -> null
      - labels      = {
          - "attached_to" = "stage-vm-01"
          - "environment" = "stage"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - name        = "stage-vm-01-disk" -> null
      - product_ids = [] -> null
      - size        = 100 -> null
      - status      = "ready" -> null
      - type        = "network-ssd" -> null
      - zone        = "ru-central1-a" -> null
        # (3 unchanged attributes hidden)

      - disk_placement_policy {
            # (1 unchanged attribute hidden)
        }

      - hardware_generation {
          - legacy_features {
              - pci_topology = "PCI_TOPOLOGY_V1" -> null
            }
        }
    }

  # module.vm.yandex_compute_instance.vm will be destroyed
  - resource "yandex_compute_instance" "vm" {
      - created_at                = "2026-03-09T20:10:28Z" -> null
      - folder_id                 = "b1gsavnjjb296b6r5ed2" -> null
      - fqdn                      = "fhmv5f7jlkobp7gkg7co.auto.internal" -> null
      - hardware_generation       = [
          - {
              - generation2_features = []
              - legacy_features      = [
                  - {
                      - pci_topology = "PCI_TOPOLOGY_V2"
                    },
                ]
            },
        ] -> null
      - id                        = "fhmv5f7jlkobp7gkg7co" -> null
      - labels                    = {
          - "environment" = "stage"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - metadata                  = {
          - "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3Nz... ivancov.a.e@yandex.ru"
        } -> null
      - name                      = "stage-vm-01" -> null
      - network_acceleration_type = "standard" -> null
      - platform_id               = "standard-v2" -> null
      - status                    = "running" -> null
      - zone                      = "ru-central1-a" -> null
        # (5 unchanged attributes hidden)

      - boot_disk {
          - auto_delete = true -> null
          - device_name = "fhmp2u8ohlki07s0unl4" -> null
          - disk_id     = "fhmp2u8ohlki07s0unl4" -> null
          - mode        = "READ_WRITE" -> null

          - initialize_params {
              - block_size  = 4096 -> null
              - image_id    = "fd8vn6ra61c01hq58q75" -> null
                name        = null
              - size        = 20 -> null
              - type        = "network-hdd" -> null
                # (3 unchanged attributes hidden)
            }
        }

      - metadata_options {
          - aws_v1_http_endpoint = 1 -> null
          - aws_v1_http_token    = 2 -> null
          - gce_http_endpoint    = 1 -> null
          - gce_http_token       = 1 -> null
        }

      - network_interface {
          - index              = 0 -> null
          - ip_address         = "10.128.0.5" -> null
          - ipv4               = true -> null
          - ipv6               = false -> null
          - mac_address        = "d0:0d:1f:2b:cf:3a" -> null
          - nat                = true -> null
          - nat_ip_address     = "89.169.153.43" -> null
          - nat_ip_version     = "IPV4" -> null
          - security_group_ids = [] -> null
          - subnet_id          = "e9bk8seugvv4qf09cli2" -> null
            # (1 unchanged attribute hidden)
        }

      - placement_policy {
          - host_affinity_rules       = [] -> null
          - placement_group_partition = 0 -> null
            # (1 unchanged attribute hidden)
        }

      - resources {
          - core_fraction = 100 -> null
          - cores         = 4 -> null
          - gpus          = 0 -> null
          - memory        = 8 -> null
        }

      - scheduling_policy {
          - preemptible = false -> null
        }

      - secondary_disk {
          - auto_delete = false -> null
          - device_name = "fhmkrftvtrs2b84n6tc8" -> null
          - disk_id     = "fhmkrftvtrs2b84n6tc8" -> null
          - mode        = "READ_WRITE" -> null
        }
    }

Plan: 0 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  - disk_id     = "fhmkrftvtrs2b84n6tc8" -> null
  - disk_name   = "stage-vm-01-disk" -> null
  - external_ip = "89.169.153.43" -> null
  - internal_ip = "10.128.0.5" -> null
  - vm_id       = "fhmv5f7jlkobp7gkg7co" -> null
  - vm_name     = "stage-vm-01" -> null

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

module.vm.yandex_compute_instance.vm: Destroying... [id=fhmv5f7jlkobp7gkg7co]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmv5f7jlkobp7gkg7co, 00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmv5f7jlkobp7gkg7co, 00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmv5f7jlkobp7gkg7co, 00m30s elapsed]
module.vm.yandex_compute_instance.vm: Destruction complete after 38s
module.vm.yandex_compute_disk.additional_disk: Destroying... [id=fhmkrftvtrs2b84n6tc8]
module.vm.yandex_compute_disk.additional_disk: Destruction complete after 7s

Destroy complete! Resources: 2 destroyed.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\stage> 
```

## Тестирование PROD окружения

```bash
cd ../prod

# 1. Редактирование prod.tfvars
# prod.tfvars

# 2. Инициализация
terraform init

# 3. Проверка плана
terraform plan -var-file=prod.tfvars

# 4. Применение (опционально)
terraform apply -var-file=prod.tfvars

# 5. Удаление
terraform destroy -var-file=prod.tfvars
```

```powershell
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod> terraform init                         
Initializing the backend...
Initializing modules...
Initializing provider plugins...
- Reusing previous version of yandex-cloud/yandex from the dependency lock file
- Using previously-installed yandex-cloud/yandex v0.191.0

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod> terraform plan -var-file="prod.tfvars" 
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 1s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "prod-vm-01"
          + "environment" = "prod"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "prod-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 100
      + status      = (known after apply)
      + type        = "network-ssd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "prod"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3Nz... ivancov.a.e@yandex.ru"
        }
      + name                      = "prod-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v3"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 8
          + memory        = 16
        }

      + scheduling_policy {
          + preemptible = false
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)

───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 

Note: You didn't use the -out option to save this plan, so Terraform can't guarantee to take exactly these actions if you run "terraform apply" now.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod> terraform apply -var-file="prod.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be created
  + resource "yandex_compute_disk" "additional_disk" {
      + block_size  = 4096
      + created_at  = (known after apply)
      + folder_id   = (known after apply)
      + id          = (known after apply)
      + labels      = {
          + "attached_to" = "prod-vm-01"
          + "environment" = "prod"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + name        = "prod-vm-01-disk"
      + product_ids = (known after apply)
      + size        = 100
      + status      = (known after apply)
      + type        = "network-ssd"
      + zone        = "ru-central1-a"

      + disk_placement_policy (known after apply)

      + hardware_generation (known after apply)
    }

  # module.vm.yandex_compute_instance.vm will be created
  + resource "yandex_compute_instance" "vm" {
      + created_at                = (known after apply)
      + folder_id                 = (known after apply)
      + fqdn                      = (known after apply)
      + gpu_cluster_id            = (known after apply)
      + hardware_generation       = (known after apply)
      + hostname                  = (known after apply)
      + id                        = (known after apply)
      + labels                    = {
          + "environment" = "prod"
          + "managed_by"  = "terraform"
          + "project"     = "future-pro-2-0"
        }
      + maintenance_grace_period  = (known after apply)
      + maintenance_policy        = (known after apply)
      + metadata                  = {
          + "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3NzaC1... ivancov.a.e@yandex.ru"
        }
      + name                      = "prod-vm-01"
      + network_acceleration_type = "standard"
      + platform_id               = "standard-v3"
      + status                    = (known after apply)
      + zone                      = "ru-central1-a"

      + boot_disk {
          + auto_delete = true
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = (known after apply)

          + initialize_params {
              + block_size  = (known after apply)
              + description = (known after apply)
              + image_id    = "fd8vn6ra61c01hq58q75"
              + name        = (known after apply)
              + size        = 20
              + snapshot_id = (known after apply)
              + type        = "network-hdd"
            }
        }

      + metadata_options (known after apply)

      + network_interface {
          + index          = (known after apply)
          + ip_address     = (known after apply)
          + ipv4           = true
          + ipv6           = (known after apply)
          + ipv6_address   = (known after apply)
          + mac_address    = (known after apply)
          + nat            = true
          + nat_ip_address = (known after apply)
          + nat_ip_version = (known after apply)
          + subnet_id      = "e9bk8seugvv4qf09cli2"
        }

      + placement_policy (known after apply)

      + resources {
          + core_fraction = 100
          + cores         = 8
          + memory        = 16
        }

      + scheduling_policy {
          + preemptible = false
        }

      + secondary_disk {
          + auto_delete = false
          + device_name = (known after apply)
          + disk_id     = (known after apply)
          + mode        = "READ_WRITE"
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + disk_id     = (known after apply)
  + external_ip = (known after apply)
  + internal_ip = (known after apply)
  + vm_id       = (known after apply)

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.vm.yandex_compute_disk.additional_disk: Creating...
module.vm.yandex_compute_disk.additional_disk: Creation complete after 8s [id=fhmg4aust9qso5ha0i08]
module.vm.yandex_compute_instance.vm: Creating...
module.vm.yandex_compute_instance.vm: Still creating... [00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still creating... [00m30s elapsed]
module.vm.yandex_compute_instance.vm: Creation complete after 34s [id=fhmu70njd49u9ug0htt4]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

disk_id = "fhmg4aust9qso5ha0i08"
disk_name = "prod-vm-01-disk"
external_ip = "93.77.184.169"
internal_ip = "10.128.0.12"
vm_id = "fhmu70njd49u9ug0htt4"
vm_name = "prod-vm-01"
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod> 

PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod> terraform destroy -var-file="prod.tfvars"
module.vm.data.yandex_compute_image.os_image: Reading...
module.vm.yandex_compute_disk.additional_disk: Refreshing state... [id=fhmg4aust9qso5ha0i08]
module.vm.data.yandex_compute_image.os_image: Read complete after 0s [id=fd8vn6ra61c01hq58q75]
module.vm.yandex_compute_instance.vm: Refreshing state... [id=fhmu70njd49u9ug0htt4]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  - destroy

Terraform will perform the following actions:

  # module.vm.yandex_compute_disk.additional_disk will be destroyed
  - resource "yandex_compute_disk" "additional_disk" {
      - block_size  = 4096 -> null
      - created_at  = "2026-03-09T20:25:54Z" -> null
      - folder_id   = "b1gsavnjjb296b6r5ed2" -> null
      - id          = "fhmg4aust9qso5ha0i08" -> null
      - labels      = {
          - "attached_to" = "prod-vm-01"
          - "environment" = "prod"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - name        = "prod-vm-01-disk" -> null
      - product_ids = [] -> null
      - size        = 100 -> null
      - status      = "ready" -> null
      - type        = "network-ssd" -> null
      - zone        = "ru-central1-a" -> null
        # (3 unchanged attributes hidden)

      - disk_placement_policy {
            # (1 unchanged attribute hidden)
        }

      - hardware_generation {
          - legacy_features {
              - pci_topology = "PCI_TOPOLOGY_V1" -> null
            }
        }
    }

  # module.vm.yandex_compute_instance.vm will be destroyed
  - resource "yandex_compute_instance" "vm" {
      - created_at                = "2026-03-09T20:26:03Z" -> null
      - folder_id                 = "b1gsavnjjb296b6r5ed2" -> null
      - fqdn                      = "fhmu70njd49u9ug0htt4.auto.internal" -> null
      - hardware_generation       = [
          - {
              - generation2_features = []
              - legacy_features      = [
                  - {
                      - pci_topology = "PCI_TOPOLOGY_V2"
                    },
                ]
            },
        ] -> null
      - id                        = "fhmu70njd49u9ug0htt4" -> null
      - labels                    = {
          - "environment" = "prod"
          - "managed_by"  = "terraform"
          - "project"     = "future-pro-2-0"
        } -> null
      - metadata                  = {
          - "ssh-keys" = "ubuntu:ssh-ed25519 AAAAC3Nza... ivancov.a.e@yandex.ru"
        } -> null
      - name                      = "prod-vm-01" -> null
      - network_acceleration_type = "standard" -> null
      - platform_id               = "standard-v3" -> null
      - status                    = "running" -> null
      - zone                      = "ru-central1-a" -> null
        # (5 unchanged attributes hidden)

      - boot_disk {
          - auto_delete = true -> null
          - device_name = "fhmaac8i83gkomo6k3g7" -> null
          - disk_id     = "fhmaac8i83gkomo6k3g7" -> null
          - mode        = "READ_WRITE" -> null

          - initialize_params {
              - block_size  = 4096 -> null
              - image_id    = "fd8vn6ra61c01hq58q75" -> null
                name        = null
              - size        = 20 -> null
              - type        = "network-hdd" -> null
                # (3 unchanged attributes hidden)
            }
        }

      - metadata_options {
          - aws_v1_http_endpoint = 1 -> null
          - aws_v1_http_token    = 2 -> null
          - gce_http_endpoint    = 1 -> null
          - gce_http_token       = 1 -> null
        }

      - network_interface {
          - index              = 0 -> null
          - ip_address         = "10.128.0.12" -> null
          - ipv4               = true -> null
          - ipv6               = false -> null
          - mac_address        = "d0:0d:1e:38:2f:36" -> null
          - nat                = true -> null
          - nat_ip_address     = "93.77.184.169" -> null
          - nat_ip_version     = "IPV4" -> null
          - security_group_ids = [] -> null
          - subnet_id          = "e9bk8seugvv4qf09cli2" -> null
            # (1 unchanged attribute hidden)
        }

      - placement_policy {
          - host_affinity_rules       = [] -> null
          - placement_group_partition = 0 -> null
            # (1 unchanged attribute hidden)
        }

      - resources {
          - core_fraction = 100 -> null
          - cores         = 8 -> null
          - gpus          = 0 -> null
          - memory        = 16 -> null
        }

      - scheduling_policy {
          - preemptible = false -> null
        }

      - secondary_disk {
          - auto_delete = false -> null
          - device_name = "fhmg4aust9qso5ha0i08" -> null
          - disk_id     = "fhmg4aust9qso5ha0i08" -> null
          - mode        = "READ_WRITE" -> null
        }
    }

Plan: 0 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  - disk_id     = "fhmg4aust9qso5ha0i08" -> null
  - disk_name   = "prod-vm-01-disk" -> null
  - external_ip = "93.77.184.169" -> null
  - internal_ip = "10.128.0.12" -> null
  - vm_id       = "fhmu70njd49u9ug0htt4" -> null
  - vm_name     = "prod-vm-01" -> null

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

module.vm.yandex_compute_instance.vm: Destroying... [id=fhmu70njd49u9ug0htt4]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmu70njd49u9ug0htt4, 00m10s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmu70njd49u9ug0htt4, 00m20s elapsed]
module.vm.yandex_compute_instance.vm: Still destroying... [id=fhmu70njd49u9ug0htt4, 00m30s elapsed]
module.vm.yandex_compute_instance.vm: Destruction complete after 31s
module.vm.yandex_compute_disk.additional_disk: Destroying... [id=fhmg4aust9qso5ha0i08]
module.vm.yandex_compute_disk.additional_disk: Destruction complete after 10s

Destroy complete! Resources: 2 destroyed.
PS C:\w\YaProjects\architecture-future_2_0\task1\envs\prod>
```

## Проверка переиспользуемости модуля

### Тест 1: Создание кастомной конфигурации

```bash
cd ../dev

# Создайте новый файл custom.tfvars
cat > custom.tfvars << 'EOF'
vm_name   = "custom-test-vm"
cores     = 3
memory    = 6
disk_size = 75
disk_type = "network-ssd"
subnet_id = "YOUR_SUBNET_ID"
ssh_key   = "YOUR_SSH_KEY"
zone      = "ru-central1-a"

labels = {
  environment = "testing"
  purpose     = "validation"
}
EOF

# Проверка с кастомной конфигурацией
terraform plan -var-file=custom.tfvars
```

### Тест 2: Проверка валидации

```bash
# Создайте файл с некорректными значениями
cat > invalid.tfvars << 'EOF'
vm_name   = "test-vm"
cores     = 0  # Некорректное значение
memory    = -5  # Некорректное значение
disk_size = 50
subnet_id = "test"
ssh_key   = "test"
EOF

# Попытка применить - должна выдать ошибку валидации
terraform plan -var-file=invalid.tfvars

# Ожидаемый результат: ошибки валидации
```

## Проверка outputs

```bash
# После применения конфигурации
terraform output

# Проверка конкретного output
terraform output external_ip
terraform output vm_id

# Вывод в JSON формате
terraform output -json
```

## Автоматизированная проверка

Создайте скрипт для автоматической проверки всех окружений:

```bash
cat > test_all_envs.sh << 'EOF'
#!/bin/bash

ENVS=("dev" "stage" "prod")

for env in "${ENVS[@]}"; do
    echo "========================================="
    echo "Testing $env environment"
    echo "========================================="

    cd "envs/$env"

    # Инициализация
    echo "Initializing..."
    terraform init -upgrade

    # Валидация
    echo "Validating..."
    terraform validate

    # Форматирование
    echo "Checking format..."
    terraform fmt -check

    # План
    echo "Creating plan..."
    terraform plan -var-file="${env}.tfvars" -out="${env}.tfplan"

    echo "$env environment: OK"
    echo ""

    cd ../..
done

echo "All environments tested successfully!"
EOF

chmod +x test_all_envs.sh
./test_all_envs.sh
```

## Чек-лист проверки

- [ ] Terraform установлен и работает
- [ ] Yandex Cloud CLI настроен
- [ ] Переменные окружения установлены
- [ ] Подсеть создана в Yandex Cloud
- [ ] SSH ключ сгенерирован
- [ ] Файлы .tfvars отредактированы с реальными значениями
- [ ] `terraform init` выполнен успешно для всех окружений
- [ ] `terraform validate` проходит без ошибок
- [ ] `terraform plan` создает корректный план
- [ ] Различия между окружениями видны в планах
- [ ] Outputs определены и доступны
- [ ] Валидация параметров работает корректно

## Ожидаемые результаты

### DEV окружение
- 2 ядра, 4 ГБ RAM
- Диск 50 ГБ, тип network-hdd
- Прерываемая ВМ (preemptible = true)
- Платформа standard-v2

### STAGE окружение
- 4 ядра, 8 ГБ RAM
- Диск 100 ГБ, тип network-ssd
- Обычная ВМ (preemptible = false)
- Платформа standard-v2

### PROD окружение
- 8 ядер, 16 ГБ RAM
- Диск 200 ГБ, тип network-ssd
- Обычная ВМ (preemptible = false)
- Платформа standard-v3

## Устранение проблем

### Ошибка: "Error: Failed to query available provider packages"
```bash
# Очистка кэша и повторная инициализация
rm -rf .terraform .terraform.lock.hcl
terraform init
```

### Ошибка: "Error: subnet not found"
```bash
# Проверьте ID подсети
yc vpc subnet list

# Обновите subnet_id в .tfvars файле
```

### Ошибка: "Error: Unauthorized"
```bash
# Обновите токен
export YC_TOKEN=$(yc iam create-token)
```

### Ошибка: "Error: quota exceeded"
```bash
# Проверьте квоты
yc resource-manager quota list

# Запросите увеличение квот или удалите неиспользуемые ресурсы
```

## Дополнительные проверки

### Проверка state файла
```bash
# Просмотр состояния
terraform show

# Список ресурсов в state
terraform state list

# Детали конкретного ресурса
terraform state show module.vm.yandex_compute_instance.vm
```

### Проверка графа зависимостей
```bash
# Генерация графа
terraform graph | dot -Tpng > graph.png

# Просмотр graph.png
```

## Заключение

После успешного прохождения всех проверок модуль готов к использованию в production и может быть включен в пул-реквест.
