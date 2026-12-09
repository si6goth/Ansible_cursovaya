# Ansible_cursovaya — автоматизация инфраструктуры

Учебный проект по проектированию и автоматизации тестовой инфраструктуры с Ansible.

## Архитектура

- **web1** — Ubuntu 22.04, Nginx reverse proxy и frontend в Docker Compose.
- **db1** — Ubuntu 22.04 и PostgreSQL.
- **backup** — ежедневный `pg_dump` в custom-формате, хранение 14 дней.
- **Vagrant** создает две виртуальные машины в приватной сети `192.168.56.0/24`.

## Структура репозитория

```text
ansible/
  inventories/{vagrant,production}/
  group_vars/all.yml
  roles/{base,postgres,backup,docker,nginx}/
playbooks/{site,backup-restore}.yml
app/{compose.yml,site/index.html}
docs/FIGMA_SPEC.md
.github/workflows/ansible-lint.yml
Vagrantfile
```

## Требования

- VirtualBox 7.x и Vagrant 2.4+
- Python 3.10+ и Ansible Core 2.15+ на управляющей машине
- SSH-клиент
- Около 4 ГБ свободной оперативной памяти для двух ВМ

На Windows рекомендуется запускать управляющие команды из WSL2.

## Запуск локального стенда

Из корня репозитория:

```bash
python3 -m pip install ansible-core ansible-lint yamllint
vagrant up
ansible-galaxy collection install -r requirements.yml
vagrant ssh-config web
vagrant ssh-config db
ansible -i ansible/inventories/vagrant/hosts.yml all -m ping
```

Inventory использует стандартные приватные ключи Vagrant в каталоге `.vagrant/`. Если Vagrant использует другой provider или путь к ключу отличается, обновите `ansible_ssh_private_key_file` по выводу `vagrant ssh-config`.

Пароль базы необходимо передать отдельно (не коммитить его):

```bash
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/site.yml \
  -e 'postgresql_password=ЗАДАЙТЕ_СЛОЖНЫЙ_ПАРОЛЬ'
```

После развертывания откройте [http://127.0.0.1:8080](http://127.0.0.1:8080) или проверьте endpoint Nginx:

```bash
curl http://192.168.56.10/health
```

## Резервное копирование

Роль `backup` настраивает cron на ежедневный запуск в 02:15. Дампы создаются в `/var/backups/postgresql`, формат — PostgreSQL custom.

Ручной запуск:

```bash
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/backup-restore.yml --tags backup
```

Восстановление — потенциально разрушительная операция. Сначала сохраните текущее состояние базы и проверьте выбранный дамп:

```bash
ansible-playbook -i ansible/inventories/vagrant/hosts.yml playbooks/backup-restore.yml \
  --tags restore \
  -e backup_file=/var/backups/postgresql/appdb-YYYYmmdd-HHMMSS.dump
```

## Статические проверки и CI

```bash
bash scripts/check.sh
```

GitHub Actions запускает yamllint и ansible-lint при push и pull request. Успешная статическая проверка не заменяет запуск виртуальных машин и интеграционные тесты.

## Секреты и production

Не используйте значение-заглушку из `ansible/group_vars/all.yml`. Для учебного запуска передайте пароль через переменную окружения/CLI, а для постоянного использования перенесите его в Ansible Vault. Не храните реальные пароли, приватные ключи и адреса инфраструктуры в открытом репозитории.

Пример production inventory — шаблон с TEST-NET адресами. Перед production дополнительно настройте TLS, firewall, ограничение доступа к PostgreSQL, мониторинг, удаленное хранение резервных копий и регулярные тесты восстановления.

## Веб-интерфейс InfraControl

Адаптивная панель управления находится в `app/site/index.html`. В интерфейсе доступны разделы «Обзор», «Инфраструктура», «Автоматизация» и «Резервные копии». Навигация между разделами работает на стороне браузера; интерфейс демонстрирует параметры из конфигурации проекта и не получает реальные метрики или состояние ВМ через API. Команды backup/restore показаны как инструкции и не запускаются нажатием кнопок.

Спецификация визуального макета — `docs/FIGMA_SPEC.md`. HTML-интерфейс и файл макета Figma — разные артефакты: опубликованная ссылка на Figma и публичный URL развернутого приложения пока не настроены.

## Ограничения

Стенд предназначен для лабораторной демонстрации. Нагрузочное и интеграционное тестирование следует проводить на запущенных ВМ и фиксировать фактические результаты; в репозитории не заявляются не выполненные тесты.
