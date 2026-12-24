# dehelper — apt-репозиторий для ALT Linux

Пакет `dehelper` применяет настройки модуля 1 (страницы 665–675) и модуля 2 (страницы 676–686) демоэкзамена DE26 на ALT-машинах стенда: имена/FQDN и IPv4, пользователей и SSH, BIND на HQ-SRV, часовой пояс `Asia/Irkutsk`; Samba DC и ввод HQ-CLI в домен, RAID0, NFS, NTP, Ansible, Docker, LAMP, nginx и проброс портов. Для EcoRouter содержит CLI-шаблоны (GRE, OSPFv2, NAT/PAT, DHCP, порты, NTP, `security none`, часовой пояс `utc+8`).

## Подключение репозитория и установка

На ALT Linux p10 готовый скрипт:

```sh
apt-get update && apt-get install curl --fix-missing
curl -fsSL https://sysahelper.github.io/dehelper/install.sh | bash
```

Или вручную:

```sh
# https-метод для apt (если ещё не установлен)
apt-get update
apt-get install -y apt-https

# источник dehelper
echo "rpm https://sysahelper.github.io/dehelper noarch classic" | tee /etc/apt/sources.list.d/dehelper.list
apt-get update
apt-get install -y dehelper
dehelper list
```

Пакет один на все 4 ALT-машины (`isp`, `hq-srv`, `hq-cli`, `br-srv`), при `apply` выбирается профиль текущей ВМ.

## Команды пакета

| Команда | Что делает |
|---|---|
| `dehelper list` | список узлов и профилей |
| `dehelper bind <ID> [--timezone TZ]` | привязать текущую ВМ к профилю (`isp`, `hq-srv`, `hq-cli`, `br-srv`) и сохранить часовой пояс (по умолчанию `Asia/Irkutsk`; `--time` — синоним `--timezone`) |
| `dehelper apply [--node ID] [--no-restart]` | применить только профиль текущей ВМ: hostname/FQDN, `/etc/net/ifaces/*`, NAT на ISP, а также модуль 2 (NTP, RAID, NFS, Samba DC/домен, Ansible, Docker, LAMP, nginx) |
| `dehelper check [--node ID]` | проверить настройки: пакеты, сеть и маршруты, DNS, NAT, службы, порты, HTTP, RAID/NFS, Samba DC и домен, Ansible ping, Docker, LAMP, nginx; вывод `OK`/`WARN`/`FAIL`, код 1 при ошибках |
| `dehelper show [--node ID] [раздел...]` | вывести содержимое (`cat`) конфигов профиля текущей ВМ: без раздела — все файлы, с разделами — только выбранные (`--iptables`/`--nat`, `--network`, `--interfaces`, `--sysctl`/`--forward`, `--ssh`, `--dns`/`--bind`, `--user`, `--timezone`, `--hostname`, `--node-file`, `--config`, `--all`; можно писать без `--`, например `dehelper show iptables`); отсутствующие файлы помечаются `(missing)` |
| `dehelper packages [--node ID] [--install]` | проверить пакеты через `rpm -q`; с `--install` — `apt-get update` и `apt-get install -y --no-remove` только недостающих |
| `dehelper ecorouter render <hq-rtr\|br-rtr> [Np]` | вывести готовые CLI-команды целиком или только шаг `Np` (`1p`, `2p`, `3p`, …) |
| `dehelper ecorouter push <ID> --host HOST [--user USER]` | отправить команды по SSH (пароль интерактивно или через `DEHELPER_SSH_PASSWORD` + `sshpass`) |
| `dehelper deploy <ID> [--host HOST] [--user USER] [--port PORT] [--no-restart]` | одна команда для любой машины: для роутеров рендерит CLI и отправляет по SSH, для ALT-машин копирует dehelper и выполняет `apply --node ID` на удалённой машине (по умолчанию `sshuser`/2026 для `hq-srv`/`br-srv`, `root`/22 для `isp`/`hq-cli`, для роутеров `admin`/22; без `--host` берётся FQDN из профиля; пароль SSH интерактивно или через `DEHELPER_SSH_PASSWORD` + `sshpass`) |

Часовой пояс для ALT-машин задаётся при привязке: `dehelper bind isp --timezone Europe/Moscow` или `--time Europe/Frankfurt`; без флага ставится `Asia/Irkutsk` (UTC+8). В CLI-шаблонах EcoRouter стоит `ntp timezone utc+8` (Asia/Irkutsk) с комментарием, что значение можно поменять под другой регион. `dehelper ecorouter render hq-rtr 1p` (или `2p`, `3p`, …; для BR-RTR до `13p`, для HQ-RTR до `14p`) выводит только соответствующий шаг шаблона — удобно для консоли Proxmox. На HQ-CLI модуль 2 включает статический адрес `192.168.200.2/24` с DNS `192.168.0.2` (BR-SRV), чтобы работал ввод в домен; для DHCP поменяйте профиль `hq-cli.conf` и DNS на HQ-RTR.

## Содержимое

- `install.sh` — скрипт подключения репозитория и установки пакета
- `noarch/RPMS.classic/dehelper-1.0.0-alt2.noarch.rpm`
- `noarch/base/` — индексы ALT apt (`pkglist.classic`, `pkglist.classic.xz`, `release`, `release.classic`)

SHA-256 пакета: `da69f3df81f744f7569522e0adf53d225bb175727b3f0519a48432f64c0b28c1`.
