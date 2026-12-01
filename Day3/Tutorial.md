<!-- {% raw %} -->
# Day 3: Disable root login over SSH

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task covers all three app servers: `stapp01`, `stapp02`, `stapp03`.

## Goals

By the end of this tutorial you can:

- explain what `PermitRootLogin` does;
- change the `sshd` configuration safely;
- tell the difference between what a file says and what is in effect.

## Theory

- **`sshd`** is the service that accepts SSH connections. Its main configuration file is `/etc/ssh/sshd_config`.
- **`PermitRootLogin no`** blocks direct root login over SSH. You can still log in as a regular user and use `sudo`.
- **Why?** Everyone knows the name `root`, so password attacks target it. Personal accounts also make logs show who did what.
- **The first value wins.** `sshd` takes each setting from the first place it finds it. The line `Include /etc/ssh/sshd_config.d/*.conf` is usually near the top, so a file there can override a line you add further down.
- **The file and the running service are separate.** A change takes effect after a restart or reload.

## Part 1: Without Ansible (manual)

Repeat these steps on **all three servers**.

> Warning: keep your current SSH session open until you finish. If something breaks, you fix it from that session.

### 1. Connect to the server

From the jump host:

```bash
ssh <ssh_user>@<server>
```

### 2. Check the current state

```bash
sudo sshd -T | grep -i permitrootlogin
sudo grep -ri permitrootlogin /etc/ssh/sshd_config /etc/ssh/sshd_config.d/
```

The first command shows the value in effect. The second shows which files set it.

### 3. Make a backup

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
```

### 4. Change the setting

```bash
sudo vi /etc/ssh/sshd_config
```

- Add `PermitRootLogin no` at the **top** of the file.
- Put `#` in front of every other active `PermitRootLogin` line found in step 2.

### 5. Check the syntax

```bash
sudo sshd -t
```

No output means the syntax is valid. If you see an error, fix it before restarting.

### 6. Restart the service

```bash
sudo systemctl restart sshd
```

### 7. Verify the result

```bash
sudo sshd -T | grep -i permitrootlogin
```

Expected output:

```
permitrootlogin no
```

From a **new terminal** on the jump host, test both cases:

```bash
ssh <ssh_user>@<server>   # should log in
ssh root@<server>         # should show Permission denied
```

## Part 2: With Ansible

By hand, you repeated seven steps three times. The playbook does it with one command.

| Manual | In the playbook |
|---|---|
| Search with `grep` | `find` and `replace` |
| Add a line with `vi` | `lineinfile` with `insertbefore: BOF` |
| `sshd -t` | `validate: /usr/sbin/sshd -t -f %s` |
| `systemctl restart sshd` | `notify` and the `Restart sshd` handler |
| `sshd -T` | `command` and `assert` |

Key ideas:

- A **handler** runs only if a task that notifies it makes a change.
- **`meta: flush_handlers`** restarts immediately instead of at the end of the play, so the check sees the new state.
- **`changed_when: false`** tells Ansible that a read-only command does not count as a change.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day3/ansible
ansible app -m ping
ansible-playbook playbook.yml --syntax-check
ansible-playbook playbook.yml
```

Or with one command (from the repository folder): `scripts/run.sh 3`.

`PLAY RECAP` should show `failed=0` and `unreachable=0` for all three servers. A second run shows `changed=0`.

## Check yourself

1. Why might `PermitRootLogin no` not work if you add it at the end of the file?
2. What is the difference between `sshd -t` and `sshd -T`?
3. When does a handler not run?

<details markdown="1">
<summary>Answers</summary>

1. `sshd` uses the first value it reads. Also, if the file ends with a `Match` block, the line becomes part of that block.
2. `-t` checks the syntax; `-T` prints the settings in effect.
3. When none of the tasks that notify it makes a change.

</details>
<!-- {% endraw %} -->
