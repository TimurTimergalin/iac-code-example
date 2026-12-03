# iac-code-example

Исходники демонстрационного GitOps-стенда. Этот репозиторий пушится вручную. Релиз не запускается сам: в GitHub откройте Actions, workflow `release` и нажмите **Run workflow**. Он соберёт образ и закоммитит в [iac-config-example](https://github.com/TimurTimergalin/iac-config-example) актуальные Terraform-файлы, Helm-чарт и манифесты Flux с новым тегом.

## Что поднимается

OpenTofu в Yandex Cloud создаёт бакет для стейта, сеть, Container Registry и ВМ (2 vCPU, 6 ГБ) с публичным IP. На ВМ cloud-init ставит Minikube. Flux на кластере применяет тот же Terraform и Helm-релиз страницы. Страница открывается на `http://<публичный-ip>:30080` и показывает тег образа.

Стейт основной инфраструктуры лежит в Object Storage, объект `infra/terraform.tfstate` бакета `timurtimergalin-iac-demo-tfstate`. Бакет создаёт отдельный стек `infra/state`, потому что backend нельзя использовать до появления бакета. У стека бакета локальный стейт, он не коммитится.

## Локальные файлы

Их нет в git:

- `~/iac-demo/authorized_key.json` — авторизованный ключ сервисного аккаунта
- `~/iac-demo/static-key.txt` — две строки: идентификатор статического ключа и секрет
- `~/.ssh/iac-demo` — SSH-ключ ВМ
- `secrets/` — tfvars, которые собирает `scripts/bootstrap.sh`

## Подъём

```bash
scripts/bootstrap.sh
```

Flux ставится в кластер скриптом `scripts/install-flux.sh`: `flux install` и `flux/source.yaml`. В конфиг-репозиторий эта установка не пишется. Дальше вручную запустите workflow `release`: он пушит образ в `cr.yandex/<registry-id>/web` и коммитит желаемое состояние.

Секреты Actions репозитория кода: `YC_SA_KEY`, `YC_REGISTRY_ID`, `CONFIG_REPO_TOKEN`.
