# dehelper — apt-репозиторий для ALT Linux

Пакет `dehelper` применяет настройки заданий 1 и 2 демоэкзамена DE26 на ALT-машинах стенда.

## Подключение репозитория и установка

На ALT Linux p10 готовый скрипт:

```sh
curl -fsSL https://sysahelper.github.io/dehelper/install.sh | sudo bash
```

Или вручную:

```sh
# https-метод для apt (если ещё не установлен)
sudo apt-get update
sudo apt-get install -y apt-https

# источник dehelper
echo "rpm https://sysahelper.github.io/dehelper noarch classic" | sudo tee /etc/apt/sources.list.d/dehelper.list
sudo apt-get update
sudo apt-get install -y dehelper
dehelper list
```

Пакет один на все 4 ALT-машины (`isp`, `hq-srv`, `hq-cli`, `br-srv`), при `apply` выбирается профиль текущей ВМ.

## Команды пакета

| Команда | Что делает |
|---|---|
| `dehelper list` | список узлов и профилей |
| `dehelper bind <ID> [--timezone TZ]` | привязать текущую ВМ к профилю (`isp`, `hq-srv`, `hq-cli`, `br-srv`) и сохранить часовой пояс (по умолчанию `Europe/Moscow`; `--time` — синоним `--timezone`) |
| `dehelper apply [--node ID] [--no-restart]` | применить только профиль текущей ВМ: hostname/FQDN, `/etc/net/ifaces/*`, на ISP — `ip_forward` и NAT в `/etc/sysconfig/iptables` |
| `dehelper packages [--node ID] [--install]` | проверить пакеты через `rpm -q`; с `--install` — `apt-get update` и `apt-get install -y --no-remove` только недостающих |
| `dehelper ecorouter render <hq-rtr\|br-rtr>` | вывести готовые CLI-команды |
| `dehelper ecorouter push <ID> --host HOST [--user USER]` | отправить команды по SSH (пароль интерактивно или через `DEHELPER_SSH_PASSWORD` + `sshpass`) |

Часовой пояс для ALT-машин задаётся при привязке: `sudo dehelper bind isp --timezone Asia/Irkutsk` или `--time Europe/Frankfurt`; без флага ставится `Europe/Moscow`. В CLI-шаблонах EcoRouter стоит `ntp timezone utc+3` (Europe/Moscow) с комментарием, что значение нужно менять под регион демо.

## Содержимое

- `install.sh` — скрипт подключения репозитория и установки пакета
- `noarch/RPMS.classic/dehelper-1.0.0-alt1.noarch.rpm`
- `noarch/base/` — индексы ALT apt (`pkglist.classic`, `pkglist.classic.xz`, `release`, `release.classic`)

SHA-256 пакета: `7049bc8f60df17ae508948ba3f853e232df349138a7658b940d169f55ec113e6`.
