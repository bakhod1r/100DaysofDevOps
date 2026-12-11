<!-- {% raw %} -->
# Day 13: IPtables installation and configuration

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

On all three app servers: port **6400** open only for the load balancer `stlb01`, rules kept after reboot.

## Theory

| Package | Gives |
|---|---|
| `iptables` | the `iptables` command |
| `iptables-services` | the `iptables` service and `/etc/sysconfig/iptables` |

- iptables checks rules **from the top** and stops at the first match. So the order is:
  1. `ACCEPT` port 6400 from stlb01
  2. `REJECT` port 6400 from everyone
- `iptables -I INPUT 1` puts a rule on top. `-A` puts it at the bottom, after the default `REJECT all`, where it never matches.
- Rules live in memory. `iptables-save > /etc/sysconfig/iptables` writes them to disk; the enabled service loads that file at boot.
- Trap: start the service **before** adding rules. The start loads the file and replaces what is in memory.

## Part 1: Without Ansible (manual)

On each app server (`ssh tony@stapp01`, `steve@stapp02`, `banner@stapp03`):

### 1. Install and start

```bash
sudo yum install -y iptables iptables-services
sudo systemctl enable --now iptables
```

### 2. Find the load balancer IP

```bash
getent ahostsv4 stlb01
```

### 3. Add the rules (REJECT first, then ACCEPT above it)

```bash
LBR=$(getent ahostsv4 stlb01 | awk 'NR==1{print $1}')
sudo iptables -I INPUT 1 -p tcp --dport 6400 -j REJECT
sudo iptables -I INPUT 1 -p tcp --dport 6400 -s $LBR -j ACCEPT
sudo iptables -L INPUT -n --line-numbers
```

### 4. Save

```bash
sudo iptables-save | sudo tee /etc/sysconfig/iptables >/dev/null
grep 6400 /etc/sysconfig/iptables
systemctl is-enabled iptables      # enabled
```

### 5. Verify

```bash
curl -m 5 http://stapp01:6400      # from the jump host: fails
ssh loki@stlb01 curl -s -o /dev/null -w '%{http_code}\n' http://stapp01:6400   # from the LBR: answers
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install` | `package` with both names |
| `systemctl enable --now` | `service`, before any rule |
| `getent` | `shell`, result in `lbr` |
| `iptables -I INPUT 1` | `iptables` module, `action: insert`, `rule_num: 1` (REJECT first, ACCEPT second) |
| `iptables-save` | `shell`, only when a rule changed |
| check order | `assert` on the saved file |

### Run it

```bash
make day13
make bash13
make day13 PORT=5004       # if your lab uses another port
```

## Check yourself

1. Why is ACCEPT inserted after REJECT, if it must be checked before it?
2. Why start the service before adding rules?
3. What happens to unsaved rules after a reboot?

<details markdown="1">
<summary>Answers</summary>

1. Each `-I INPUT 1` pushes the earlier rule down. The last inserted rule ends up on top.
2. The start loads `/etc/sysconfig/iptables` and replaces the rules in memory.
3. They are lost. The service loads only what is in `/etc/sysconfig/iptables`.

</details>
<!-- {% endraw %} -->
