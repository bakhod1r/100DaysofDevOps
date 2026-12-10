<!-- {% raw %} -->
# Day 12: Linux network services

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Apache must answer on port **3003** on all three app servers. One of them is broken.

## Theory

A port is unreachable for one of four reasons. Check them in this order:

| # | Question | Command | Fix |
|---|---|---|---|
| 1 | Who holds the port? | `sudo ss -ltnp \| grep 3003` | another program (often `sendmail`): stop and disable it |
| 2 | Does Apache want this port? | `grep ^Listen /etc/httpd/conf/httpd.conf` | `Listen 3003` |
| 3 | Is httpd running? | `systemctl status httpd` | `systemctl enable --now httpd` |
| 4 | Does the firewall let it in? | `sudo iptables -L INPUT -n --line-numbers` | insert an ACCEPT rule **above** the REJECT |

- Works on the server (`curl localhost:3003`) but not from the jump host: the firewall.
- `Address already in use` in `journalctl -u httpd`: another program holds the port.
- iptables reads rules from the top. An ACCEPT added at the end (`-A`) comes after `REJECT all` and never matches. Use `-I INPUT 1`.
- Rules in memory are lost on reboot. `iptables-save > /etc/sysconfig/iptables` keeps them.

## Part 1: Without Ansible (manual)

### 1. Find the faulty server (from the jump host)

```bash
for s in stapp01 stapp02 stapp03; do curl -s -m 5 -o /dev/null -w "$s %{http_code}\n" http://$s:3003; done
```

`000` means no answer.

### 2. On that server, find the reason

```bash
sudo ss -ltnp | grep 3003
sudo systemctl status httpd
sudo journalctl -u httpd -n 20 --no-pager
sudo iptables -L INPUT -n --line-numbers
```

### 3. Fix

Another program on the port:

```bash
sudo systemctl stop sendmail
sudo systemctl disable sendmail
sudo systemctl enable --now httpd
```

Firewall:

```bash
sudo iptables -I INPUT 1 -p tcp --dport 3003 -m conntrack --ctstate NEW -j ACCEPT
sudo iptables-save | sudo tee /etc/sysconfig/iptables >/dev/null
```

### 4. Verify (from the jump host)

```bash
curl http://stapp01:3003
curl http://stapp02:3003
curl http://stapp03:3003
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `ss -ltnp` | `shell`, lists programs other than httpd on the port |
| stop sendmail | `service` with `state: stopped`, `enabled: false` |
| `Listen 3003` | `lineinfile` with `validate: httpd -t -f %s` |
| `iptables -I INPUT 1` | `iptables` module with `action: insert`, `rule_num: 1` |
| curl from the jump host | `uri` on localhost |

The playbook runs on all three servers. On the healthy ones it changes nothing important.

### Run it

```bash
make day12                 # port 3003
make day12 PORT=8080       # another port
make bash12
make bash12 SERVER=stapp02 PORT=3003
```

## Check yourself

1. Why does `iptables -A INPUT ... ACCEPT` not help?
2. Why disable sendmail and not only stop it?
3. Why is flushing the firewall not allowed?

<details markdown="1">
<summary>Answers</summary>

1. It goes below the `REJECT all` rule, and iptables stops at the first match.
2. A stopped but enabled service takes the port again after a reboot.
3. It opens every port on the server. The task asks to open only one.

</details>
<!-- {% endraw %} -->
