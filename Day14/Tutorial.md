<!-- {% raw %} -->
# Day 14: Linux process troubleshooting

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Apache is down on one app server. Find it, fix it, and make Apache run on port **5004** on all three.

## Theory

- Only one program can listen on a port. The second one fails with `Address already in use`.
- `systemctl status httpd` shows the error; `ss -ltnp` shows **who** holds the port.
- In this lab the usual cause is `sendmail` listening on `127.0.0.1:5004`.
- Apache takes its port from the `Listen` line in `/etc/httpd/conf/httpd.conf`.

| Symptom | Cause | Fix |
|---|---|---|
| `could not bind to address ...:5004` | another program on the port | stop that program |
| httpd active, but on another port | wrong `Listen` | `Listen 5004`, restart |
| `httpd -t` fails | broken config | fix the line it names |

## Part 1: Without Ansible (manual)

### 1. Find the faulty host (from the jump host)

```bash
for h in stapp01 stapp02 stapp03; do curl -s -o /dev/null -m 5 -w "$h %{http_code}\n" http://$h:5004; done
```

`000` = no answer. Log in to that host (`ssh tony@stapp01`, `steve@stapp02`, `banner@stapp03`).

### 2. See why httpd is down

```bash
sudo systemctl status httpd          # (98)Address already in use ... 5004
sudo ss -ltnp 'sport = :5004'        # users:(("sendmail",pid=...))
```

### 3. Free the port

```bash
sudo systemctl stop sendmail
sudo systemctl disable sendmail
```

Not a service? `sudo kill <pid>`.

### 4. Check the port in the config

```bash
grep -n '^Listen' /etc/httpd/conf/httpd.conf     # must be one line: Listen 5004
sudo sed -i 's/^Listen .*/Listen 5004/' /etc/httpd/conf/httpd.conf
sudo httpd -t
```

### 5. Start and verify

```bash
sudo systemctl enable --now httpd
systemctl is-active httpd            # active
sudo ss -ltnp 'sport = :5004'        # users:(("httpd",...))
```

Repeat steps 4 and 5 on the other two servers.

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `systemctl status` | `command: systemctl is-active`, shown with `debug` |
| `ss -ltnp` | `shell`, result in `squatters` |
| `systemctl stop/disable` | `service`, `state: stopped`, `enabled: false` |
| `sed` on `Listen` | `lineinfile` |
| `systemctl enable --now` | `service`, restarted only if `Listen` changed |
| check | `ss ... | grep httpd` |

### Run it

```bash
make day14
make bash14
make day14 PORT=8083       # if your lab uses another port
```

## Check yourself

1. httpd fails with `Address already in use`. Which command shows the program on the port?
2. Why disable sendmail, not only stop it?
3. Why does the check use `ss`, not `curl`?

<details markdown="1">
<summary>Answers</summary>

1. `ss -ltnp 'sport = :5004'` (as root, to see the program name and PID).
2. A stopped service starts again at boot and takes the port before httpd.
3. The task asks for a running service. The servers may have no page, and a firewall may block `curl`.

</details>
<!-- {% endraw %} -->
