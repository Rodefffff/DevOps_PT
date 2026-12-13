# DevOps Pet Project: Automated Deployment & Infrastructure

Инфраструктурный проект, демонстрирующий настройку Linux-сервера, контейнеризацию веб-приложения с базой данных, автоматизацию деплоя (CI/CD) и резервное копирование.

## Архитектура

```text
[ Developer ] ──(git push)──> [ GitHub Repository ]
                                      │
                               (GitHub Actions)
                                      ▼
┌────────────────────── Ubuntu VM (Linux) ──────────────────────┐
│                                                               │
│  [ Self-Hosted Runner ] ──(build & deploy)──┐                 │
│                                             ▼                 │
│  [ User ] ──(HTTP:80)──> [ Nginx ] ──> [ FastAPI ] ──> [ PostgreSQL ]
│                                                           │   │
│  [ Cron (03:00) ] ───────(pg_dump + gzip)─────────────────┘   │
└───────────────────────────────────────────────────────────────┘
```

## Стек технологий
* **OS & Security:** Ubuntu Linux, UFW (Firewall), Fail2ban, SSH key-based auth, Cron.
* **Containerization:** Docker (Multi-stage build, non-root user), Docker Compose (isolated bridge network, volumes, healthchecks, log rotation).
* **Web & Database:** Nginx (Reverse Proxy), Python (FastAPI), PostgreSQL 16.
* **CI/CD:** Git, GitHub Actions (Self-hosted runner).

## Реализованные практики
1. **Безопасность Linux:** Создан непривилегированный пользователь с правами `sudo`, отключен вход по паролю и под `root`, настроены правила фаервола UFW (порты 22, 80, 443) и защита от брутфорса Fail2ban.
2. **Оптимизация Docker:** Применена multi-stage сборка образа для уменьшения его размера; процесс внутри контейнера запускается от отдельного пользователя без root-прав.
3. **Надежность Compose:** Настроены `healthcheck` для контроля готовности PostgreSQL перед запуском бэкенда, персистентные тома (`volumes`) для сохранности данных и ротация логов (`json-file`).
4. **Автоматизация CI/CD:** Настроен пайплайн в GitHub Actions на базе локального Self-hosted раннера для автоматической пересборки и обновления контейнеров при пуше в ветку `main`.
5. **Резервное копирование:** Написан Bash-скрипт для снятия дампов базы (`pg_dump`), их сжатия (`gzip`) и автоматической ротации копий старше 7 дней по расписанию `cron`.

## Быстрый запуск
1. Склонировать репозиторий:
   ```bash
   git clone https://github.com
   cd DevOps_PT
   ```
2. Создать файл переменных окружения на основе шаблона:
   ```bash
   cp .env.example .env
   ```
3. Запустить инфраструктуру:
   ```bash
   docker compose up -d --build
   ```
