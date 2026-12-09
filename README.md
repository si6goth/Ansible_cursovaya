# Автоматизация инфраструктуры с Ansible

Учебный проект: развертывание тестовой инфраструктуры с веб-сервером Nginx, PostgreSQL и автоматическим резервным копированием.

## Состав проекта

- `Vagrantfile` — две виртуальные машины для лабораторного стенда.
- `ansible/` — inventory, общие переменные и роли.
- `playbooks/` — основной сценарий и резервное копирование/восстановление.
- `.github/workflows/` — статические проверки Ansible в GitHub Actions.
- `docs/` — архитектура и порядок проверки.

## Требования

- VirtualBox 7.x и Vagrant 2.4+
- Ansible Core 2.15+ на управляющей машине
- Python 3.10+
- Для запуска локального стенда: 4 ГБ свободной RAM (две VM)

## Быстрый старт

```bash
python3 -m pip install -r requirements.txt
vagrant up
ansible-galaxy install -r requirements.yml
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/site.yml
```

Проверка веб-сервера:

```bash
curl -I http://192.168.56.10
```

## Резервное копирование

На узле базы данных роль `backup` устанавливает скрипт и cron-задачу. Для ручного запуска:

```bash
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/backup-restore.yml --tags backup
```

Восстановление выполняется отдельно, с обязательным указанием файла дампа:

```bash
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/backup-restore.yml --tags restore -e backup_file=/var/backups/postgresql/ИМЯ_ФАЙЛА.dump
```

Перед восстановлением проверьте целевую базу и сохраните текущий дамп.

## Проверки качества

```bash
ansible-lint
yamllint .
```

GitHub Actions запускает эти проверки при push и pull request.

## Безопасность

Пароли и секреты не хранятся в репозитории. Для реального окружения задавайте их через Ansible Vault или секреты CI. Пример inventory для production не содержит рабочих адресов и учетных данных.

## Примечание

Стенд предназначен для обучения и локальной проверки. Перед использованием в production необходимо отдельно настроить TLS-сертификаты, firewall, управление секретами, мониторинг, ротацию и удаленное хранение резервных копий.
