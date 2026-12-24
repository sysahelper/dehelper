# dehelper — пошаговый гайд по командам

## Этап 1. Установка пакета (на всех 4 ALT-ВМ)

**На каждой из `isp`, `hq-srv`, `hq-cli`, `br-srv` от root:**

```sh
apt-get update
apt-get install -y apt-https curl
curl -fsSL https://sysahelper.github.io/dehelper/install.sh | bash
dehelper list
```

## Этап 2. Привязка профиля и пакеты (на каждой ALT-ВМ)

**На каждой из `isp`, `hq-srv`, `hq-cli`, `br-srv` от root:**

```sh
dehelper bind isp        # или hq-srv | hq-cli | br-srv
dehelper bind isp --timezone Europe/Moscow   # если нужен другой пояс
dehelper packages --install
```

## Этап 3. Применение настроек на ALT-ВМ

**На каждой из `isp`, `hq-srv`, `hq-cli`, `br-srv` от root:**

```sh
dehelper apply
```

Если запускаешь по SSH и боишься обрыва:

```sh
dehelper apply --no-restart
systemctl restart network
systemctl restart sshd                # только hq-srv и br-srv
systemctl enable --now bind.service   # только hq-srv
```

## Этап 4. Роутеры HQ-RTR и BR-RTR

Сначала подними `isp` (Этап 3) — роутеры должны видеть `172.16.1.1` и `172.16.2.1`.

**На роутере уже должен работать SSH.** `dehelper deploy` только подключается по SSH и отправляет команды. Он не включает SSH и не создаёт пользователя. Шаблон сам создаёт пользователя `net_admin` с паролем `P@ssw0rd` и адреса `172.16.1.2`/`172.16.2.2`, поэтому на чистом роутере первичную настройку сделай из консоли Proxmox:

```sh
dehelper ecorouter render hq-rtr    # или br-rtr; вставить целиком в консоль роутера
```

Проверь SSH с контроллера:

```sh
ssh -o StrictHostKeyChecking=accept-new net_admin@172.16.1.2
ssh -o StrictHostKeyChecking=accept-new net_admin@172.16.2.2
```

Если на роутере другой логин (заводской `admin` или свой), подставь его в `--user`, а адрес — в `--host`.

Автоматически по SSH с ALT-контроллера (например, с `isp`), когда SSH на роутере уже доступен:

```sh
apt-get install -y openssh-clients sshpass
export DEHELPER_SSH_PASSWORD='P@ssw0rd'   # пароль SSH роутера

dehelper deploy hq-rtr --host 172.16.1.2 --user net_admin --port 22
dehelper deploy br-rtr --host 172.16.2.2 --user net_admin --port 22
```

## Этап 5. Серверы по SSH (одна команда с контроллера)

Перед первым `deploy` на ALT-ВМ тоже должен работать SSH. На `isp` и `hq-cli` это вход `root` по паролю на порт 22. На `hq-srv`/`br-srv` после `apply` это `sshuser` на порт 2026, а до `apply` — `root` на порт 22. Если вход по паролю `root` запрещён, сначала выполни `dehelper apply` из консоли Proxmox.

С `isp` после настройки роутеров:

```sh
export DEHELPER_SSH_PASSWORD='P@ssw0rd'

dehelper deploy hq-srv --host 192.168.100.2
dehelper deploy br-srv --host 192.168.0.2

# isp и hq-cli — пользователь root, порт 22
dehelper deploy isp    --host 172.16.1.1
dehelper deploy hq-cli --host 192.168.200.2 --user root --port 22
```

Особенности:

- `hq-srv` и `br-srv` по умолчанию: `sshuser`, порт `2026`, `sudo -n`.
- `isp` и `hq-cli` по умолчанию: `root`, порт `22`.
- Если на ВМ ещё не применён `apply`, SSH на `hq-srv`/`br-srv` слушает порт `22`: `dehelper deploy hq-srv --host 192.168.100.2 --user root --port 22`.
- `--no-restart` передаётся удалённому `apply`.
- Без `--host` берётся FQDN из профиля.

Порядок для модуля 2: сначала `br-srv` (Samba DC), потом `hq-cli` (ввод в домен).

## Этап 6. Проверка

На каждой ALT-ВМ:

```sh
dehelper check
dehelper check --node hq-srv
dehelper check | grep FAIL
```

Посмотреть конфиги:

```sh
dehelper show --node isp
dehelper show --node isp --iptables
dehelper show --node isp --interfaces
dehelper show --node hq-srv --ssh
dehelper show --node hq-srv --dns
dehelper show --node hq-srv --user
dehelper show --node isp --module2
```

На роутерах:

```sh
show hostname
show ip interface brief
show ip route static
show interface tunnel.0
show ip ospf neighbor
show ip nat translations
show running-config
```

## Этап 7. Повторное применение (если что-то поменял)

```sh
# на ALT-ВМ
dehelper apply

# с контроллера на любую машину
dehelper deploy <ID> --host <IP>
```
