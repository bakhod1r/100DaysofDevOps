<!-- {% raw %} -->
# Day 6: Create a cron job

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task covers **all three app servers**: `stapp01`, `stapp02`, `stapp03`.

## Theory

- **cron** runs commands on a schedule. The daemon is called **`crond`**, and the package that provides it is **`cronie`**.
- Each user has a **crontab**: a list of schedule lines. `crontab -l` shows it, `crontab -e` edits it.
- A schedule line has five time fields and then the command:

  ```
  ┌───────── minute (0-59)
  │ ┌─────── hour (0-23)
  │ │ ┌───── day of month (1-31)
  │ │ │ ┌─── month (1-12)
  │ │ │ │ ┌─ day of week (0-7)
  │ │ │ │ │
  */5 * * * * echo hello > /tmp/cron_text
  ```

- `*/5` in the minute field means "every 5 minutes".
- `>` replaces the file each time, so `/tmp/cron_text` always holds a single `hello`. Use `>>` to append.
- Installing the package is not enough: `crond` must be **running** (and enabled, so it starts after a reboot).

## Part 1: Without Ansible (manual)

Repeat these steps on **all three servers**.

### 1. Connect to the server

From the jump host:

```bash
ssh <ssh_user>@<server>
```

### 2. Install cronie and start crond

```bash
sudo yum install -y cronie
sudo systemctl enable --now crond
```

`enable --now` starts the service now and at every boot.

### 3. Add the cron job for root

```bash
sudo crontab -e -u root
```

Add this line, then save:

```
*/5 * * * * echo hello > /tmp/cron_text
```

### 4. Verify the result

```bash
sudo crontab -l -u root
sudo systemctl is-active crond
```

Expected: the line above, and `active`.

Wait up to five minutes, then check:

```bash
cat /tmp/cron_text
```

Expected: `hello`.

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install -y cronie` | `package` module |
| `systemctl enable --now crond` | `service` with `state: started` and `enabled: true` |
| `crontab -e` | `cron` module with `minute: "*/5"` |
| `crontab -l` | `command` and `assert` |

- `hosts: "{{ target | default('app') }}"` runs on all app servers unless you pass `-e target=<server>`.
- The `cron` module tags the line with a comment (`#Ansible: sample cron job`). It finds the job by that `name`, so a second run does not add a duplicate.
- Quote the minute field (`"*/5"`): in YAML, a bare `*` starts an alias.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day6/ansible
ansible app -m ping
ansible-playbook playbook.yml --syntax-check
ansible-playbook playbook.yml
```

Or with one command (from the repository folder):

```bash
scripts/run.sh 6              # all app servers
scripts/run.sh 6 stapp01      # one server
make day6
make bash6
```

`PLAY RECAP` should show `failed=0` for all three servers. A second run shows `changed=0`.

## Check yourself

1. What does `*/5 * * * *` mean?
2. Why is installing `cronie` not enough?
3. Why does the playbook name the cron job?

<details markdown="1">
<summary>Answers</summary>

1. Run every 5 minutes, every hour, every day.
2. `crond` must be running, and enabled so that it starts again after a reboot.
3. The name lets the `cron` module recognise its own job, so the playbook stays idempotent.

</details>
<!-- {% endraw %} -->
