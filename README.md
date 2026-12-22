# dehelper — apt-репозиторий для ALT Linux

Пакет `dehelper` применяет настройки заданий 1 и 2 демоэкзамена DE26 на ALT-машинах стенда.

## Подключение репозитория и установка

На ALT Linux p10 готовый скрипт:

```sh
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
| `dehelper bind <ID> [--timezone TZ]` | привязать текущую ВМ к профилю (`isp`, `hq-srv`, `hq-cli`, `br-srv`) и сохранить часовой пояс (по умолчанию `Europe/Moscow`; `--time` — синоним `--timezone`) |
| `dehelper apply [--node ID] [--no-restart]` | применить только профиль текущей ВМ: hostname/FQDN, `/etc/net/ifaces/*`, на ISP — `ip_forward` и NAT в `/etc/sysconfig/iptables` |
| `dehelper show [--node ID]` | вывести содержимое (`cat`) всех конфигов профиля текущей ВМ: файлы интерфейсов, hostname, sysctl, iptables, sshd, sudoers, BIND, привязку и часовой пояс; отсутствующие файлы помечаются `(missing)` |
| `dehelper packages [--node ID] [--install]` | проверить пакеты через `rpm -q`; с `--install` — `apt-get update` и `apt-get install -y --no-remove` только недостающих |
| `dehelper ecorouter render <hq-rtr\|br-rtr>` | вывести готовые CLI-команды |
| `dehelper ecorouter push <ID> --host HOST [--user USER]` | отправить команды по SSH (пароль интерактивно или через `DEHELPER_SSH_PASSWORD` + `sshpass`) |

Часовой пояс для ALT-машин задаётся при привязке: `dehelper bind isp --timezone Asia/Irkutsk` или `--time Europe/Frankfurt`; без флага ставится `Europe/Moscow`. В CLI-шаблонах EcoRouter стоит `ntp timezone utc+3` (Europe/Moscow) с комментарием, что значение нужно менять под регион демо.

## Содержимое

- `install.sh` — скрипт подключения репозитория и установки пакета
- `noarch/RPMS.classic/dehelper-1.0.0-alt1.noarch.rpm`
- `noarch/base/` — индексы ALT apt (`pkglist.classic`, `pkglist.classic.xz`, `release`, `release.classic`)

SHA-256 пакета: `4370e493faa639da89cb6f5075af2f63c2459c409e06c834cadc2c74450ccacc`.
