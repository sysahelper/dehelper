# dehelper — пошаговый гайд по командам

## Этап 0. Гипервизор (Proxmox)

Убедись, что у ВМ есть нужные сетевые карты:

- `isp`: `ens18` (NAT/интернет), `ens19` (172.16.1.0/28), `ens20` (172.16.2.0/28).
- `hq-rtr`: `ens18` → сеть ISP, `ens19` → 192.168.100.0/27, `ens20` → 192.168.200.0/24, `ens21` → 192.168.99.0/24.
- `br-rtr`: `ens18` → сеть ISP, `ens19` → 192.168.0.0/28.
- `hq-srv`, `hq-cli`, `br-srv`: по одному адаптеру в своей сети.

## Этап 1. Установка пакета (на всех 4 ALT-ВМ)

На каждой из `isp`, `hq-srv`, `hq-cli`, `br-srv` от root:

```sh
apt-get update
apt-get install -y apt-https curl
curl -fsSL https://sysahelper.github.io/dehelper/install.sh | bash
dehelper list
```

## Этап 2. Привязка профиля и пакеты (на каждой ALT-ВМ)

На своей машине:

```sh
dehelper bind isp        # или hq-srv | hq-cli | br-srv
dehelper bind isp --timezone Europe/Moscow   # если нужен другой пояс
dehelper packages --install
```

## Этап 3. Применение настроек на ALT-ВМ

Из консоли Proxmox (интерфейс и SSH будут перезапущены):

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

С консоли роутера (этапы по шагам):

```sh
dehelper ecorouter render hq-rtr        # hq-rtr: шаги 1p–14p
dehelper ecorouter render hq-rtr 1p
dehelper ecorouter render br-rtr        # br-rtr: шаги 1p–13p
dehelper ecorouter render br-rtr 1p
```

Автоматически по SSH с ALT-контроллера (например, с `isp`):

```sh
apt-get install -y openssh-clients sshpass
export DEHELPER_SSH_PASSWORD='P@ssw0rd'   # пароль SSH роутера (admin)

dehelper deploy hq-rtr --host 172.16.1.2
dehelper deploy br-rtr --host 172.16.2.2
```

Без `sshpass` пароль спросится интерактивно:

```sh
dehelper deploy hq-rtr --host 172.16.1.2 --user admin --port 22
dehelper deploy br-rtr --host 172.16.2.2 --user admin --port 22
```

## Этап 5. Серверы по SSH (одна команда с контроллера)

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
