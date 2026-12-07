<!-- {% raw %} -->
# Day 9: MariaDB troubleshooting

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Work on the **database server** (`stdb01`). Its login is `STDB01_USER` in `.env`.

## Theory

Fixing a stopped service always follows the same loop: **look, find the reason, fix it, check**.

| Step | Command | What it tells you |
|---|---|---|
| State | `systemctl status mariadb` | `failed`, `inactive`, or `active (running)` |
| Reason | `journalctl -xeu mariadb -n 30` | the real error message |
| Files | `ls -ld /var/lib/mysql` | who owns the data directory |
| Disk | `df -h` | a full disk stops the database |

Common causes and how the log shows them:

| Log says | Cause | Fix |
|---|---|---|
| `Permission denied` on `/var/lib/mysql` | wrong owner or mode | `chown -R mysql:mysql /var/lib/mysql` |
| `No space left on device` | full disk | free space |
| `Can't start server: Bind on TCP/IP port` | port 3306 taken | stop the other process |
| `unknown variable` | typo in `/etc/my.cnf` or `my.cnf.d/` | fix the config line |
| `Can't open file ... Permission denied` after a restore | SELinux label | `restorecon -R /var/lib/mysql` |

Starting the service blindly does not help: read the log first.

## Part 1: Without Ansible (manual)

### 1. Connect to the database server

From the jump host:

```bash
ssh <db_user>@stdb01
```

### 2. Look at the state and the reason

```bash
sudo systemctl status mariadb
sudo journalctl -xeu mariadb --no-pager -n 30
ls -ld /var/lib/mysql
```

### 3. Fix the reason

For a wrong owner:

```bash
sudo chown -R mysql:mysql /var/lib/mysql
```

For another cause, use the table above.

### 4. Start the service and enable it at boot

```bash
sudo systemctl enable --now mariadb
```

### 5. Verify the result

```bash
sudo systemctl is-active mariadb       # active
sudo systemctl is-enabled mariadb      # enabled
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `systemctl is-active` | `command` with `failed_when: false`, so a stopped service does not stop the play |
| `chown -R mysql:mysql` | `file` with `recurse: true` |
| `systemctl enable --now` | `service` with `state: started` and `enabled: true` |
| `journalctl -xeu mariadb` | in `rescue`: runs only if the start fails, and shows the log |
| check | `assert` |

- The playbook fixes the **owner** because it is the most common cause. If mariadb still does not start, the `rescue` part prints the log, and you fix the new cause by hand.
- The `file` task changes nothing when the owner is already right, so a second run reports `changed=0`.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
scripts/run.sh 9
make day9
make bash9
```

Or by hand:

```bash
set -a; source .env; set +a
cd Day9/ansible
ansible db -m ping
ansible-playbook playbook.yml
```

## Check yourself

1. Why read the log before restarting the service?
2. Why does `systemctl enable --now` do two things?
3. Why is `failed_when: false` used on the first task?

<details markdown="1">
<summary>Answers</summary>

1. A restart fails again if the reason stays. The log names the reason.
2. `enable` makes it start at boot, `--now` also starts it right now.
3. `systemctl is-active` returns a non-zero code for a stopped service. Without it the play would stop on the very check that is meant to find the problem.

</details>
<!-- {% endraw %} -->
