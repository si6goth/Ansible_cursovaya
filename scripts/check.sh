#!/usr/bin/env bash
set -euo pipefail

ansible-playbook --syntax-check playbooks/site.yml
ansible-playbook --syntax-check playbooks/backup-restore.yml
ansible-lint playbooks/site.yml playbooks/backup-restore.yml
yamllint -s ansible playbooks requirements.yml
