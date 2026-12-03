<!-- {% raw %} -->
# Day 5: Install SELinux and disable it permanently

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task names App Server 2 (`stapp02`). That is the default; you can pick another server with `SERVER=...` (see below).

## Theory

- **SELinux** (Security-Enhanced Linux) adds mandatory access control on top of normal file permissions. A process can touch only what the policy allows, even when it runs as root.
- It has three modes:
  - `enforcing`: violations are blocked and logged.
  - `permissive`: violations are only logged.
  - `disabled`: SELinux is off.
- **Runtime mode and boot mode are different.** `setenforce 0` switches between enforcing and permissive right now, but it cannot switch to `disabled`, and it is lost on reboot.
- **`/etc/selinux/config`** sets the mode used at boot. `SELINUX=disabled` takes effect only after a reboot.
- That is why the task says to ignore the current status: `getenforce` keeps showing the old mode until the reboot.

## Packages

| Package | Purpose |
|---|---|
| `selinux-policy` | Base policy |
| `selinux-policy-targeted` | The default targeted policy |
| `libselinux-utils` | Tools such as `getenforce` and `setenforce` |
| `policycoreutils` | Policy management tools |

## Part 1: Without Ansible (manual)

### 1. Connect to the server

From the jump host:

```bash
ssh <ssh_user>@stapp02
```

### 2. Install the packages

```bash
sudo yum install -y selinux-policy selinux-policy-targeted libselinux-utils policycoreutils
```

### 3. Disable SELinux in the config file

```bash
sudo sed -i -E 's/^SELINUX=.*/SELINUX=disabled/' /etc/selinux/config
```

This replaces the whole `SELINUX=` line, so it works whatever the old value was (`enforcing`, `permissive`).

### 4. Verify the result

```bash
grep -E '^SELINUX=' /etc/selinux/config
```

Expected:

```
SELINUX=disabled
```

Do **not** reboot. The scheduled maintenance reboot applies the change.

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install` | `package` module |
| `sed -i` on the config | `lineinfile` with `regexp: '^SELINUX='` |
| `grep` | `command` and `assert` |

- `hosts: "{{ target | default('stapp02') }}"` runs on `stapp02` unless you pass `-e target=<server>`.
- `package` works on any distribution, so the playbook does not depend on `yum`.
- `lineinfile` is idempotent: it replaces the line, and a second run changes nothing.
- The playbook does not reboot and does not call `setenforce`, as the task requires.
- The `ansible.posix.selinux` module could do this too, but it needs an extra collection. `lineinfile` works with plain `ansible-core`.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day5/ansible
ansible stapp02 -m ping
ansible-playbook playbook.yml --syntax-check
ansible-playbook playbook.yml
```

Or with one command (from the repository folder):

```bash
scripts/run.sh 5              # default server: stapp02
scripts/run.sh 5 stapp01      # another server
make day5 SERVER=stapp01
```

`PLAY RECAP` should show `failed=0`. A second run shows `changed=0`.

## Check yourself

1. Why does `setenforce 0` not satisfy this task?
2. What does `getenforce` show right after the change, and why?
3. Why does the playbook avoid a reboot task?

<details markdown="1">
<summary>Answers</summary>

1. It only switches to `permissive` for the running system and is lost after a reboot. The task needs `disabled` in the config file.
2. It still shows the old mode, because the kernel reads the config file only at boot.
3. The reboot is already scheduled for tonight, and an unplanned reboot would disturb the server.

</details>
<!-- {% endraw %} -->
