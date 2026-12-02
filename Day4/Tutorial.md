<!-- {% raw %} -->
# Day 4: Executable permissions for a script

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task covers App Server 2 only: `stapp02`.

## Theory

- Every file has three permission sets: **owner** (`u`), **group** (`g`) and **others** (`o`). Each set has read (`r`), write (`w`) and execute (`x`).
- `ls -l` shows them as ten characters, for example `-rw-r--r--`: the first is the file type, then three sets of three.
- **Symbolic mode** changes only what you name. `chmod a+x` adds `x` for all (`a` = `u` + `g` + `o`) and keeps every other bit.
- **Numeric mode** sets all bits at once. `chmod 755` means `rwxr-xr-x`. It also overwrites the other bits, so use it only when you want that.
- A shell script also needs **read** permission for whoever runs it directly, because the shell must read it. Check this if another user still gets `Permission denied`.

## Part 1: Without Ansible (manual)

### 1. Connect to the server

From the jump host:

```bash
ssh <ssh_user>@stapp02
```

### 2. Look at the current permissions

```bash
ls -l /tmp/xfusioncorp.sh
```

Example before the change: `-rw-r--r-- 1 root root ... /tmp/xfusioncorp.sh`. There is no `x` anywhere.

### 3. Add execute permission for everyone

```bash
sudo chmod a+x /tmp/xfusioncorp.sh
```

### 4. Verify the result

```bash
ls -l /tmp/xfusioncorp.sh
```

Expected: `-rwxr-xr-x`, with `x` in all three sets.

Run it as a different user to confirm:

```bash
/tmp/xfusioncorp.sh
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `chmod a+x` | `file` module with `mode: a+x` |
| `ls -l` | `stat` module |
| Reading the result yourself | `assert` on `xusr`, `xgrp`, `xoth` |

- `hosts: stapp02` limits the play to App Server 2.
- `file` is idempotent: if `x` is already set for everyone, nothing changes.
- If the file does not exist, the `file` task fails, so you notice the problem.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day4/ansible
ansible stapp02 -m ping
ansible-playbook playbook.yml --syntax-check
ansible-playbook playbook.yml
```

Or with one command (from the repository folder): `scripts/run.sh 4`. It pings all app servers, but the playbook changes only `stapp02`.

`PLAY RECAP` should show `failed=0`. A second run shows `changed=0`.

## Check yourself

1. What is the difference between `chmod a+x` and `chmod 755`?
2. Why can a script with `--x--x--x` still fail for other users?
3. Why does the playbook not need a restart or handler?

<details markdown="1">
<summary>Answers</summary>

1. `a+x` only adds `x` and keeps the other bits. `755` sets all nine bits.
2. A script must be readable by whoever runs it directly, because the shell reads it.
3. Permissions apply immediately; no service has to reload anything.

</details>
<!-- {% endraw %} -->
