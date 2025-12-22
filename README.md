# Деплой кластера Postgres в Patroni-сетапе + развертывание API в k8s

## Деплой кластера Postgres

### Пререквизиты
- `python -m venv ansible11-venv` - создаем venv для установки нужной версии Ansible
- `source ansible11-venv/bin/activate` - активируем venv
- `pip install "ansible==11.*"`
- `ansible-galaxy collection install vitabaks.autobase:==2.4.1` - устанавливаем коллекцию

### Деплой
- Из папки `ansible` вызываем `ansible-playbook -i inventory.ini playbook.yaml`
- Если произошла ошибка, вызываем `ansible-playbook -i inventory.ini vitabaks.autobase.remove_cluster`

## Развертывание API

- `cd helm`
- `helm upgrade --install api-chart . -n sre-cource-student-10`