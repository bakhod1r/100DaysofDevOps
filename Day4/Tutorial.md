<!-- {% raw %} -->
# Day 4: Executable permissions for a script

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task names App Server 2 (`stapp02`). That is the default; you can pick another server with `SERVER=...` (see below).

## Theory

- Every file has three permission sets: **owner** (`u`), **group** (`g`) and **others** (`o`). Each set has read (`r`), write (`w`) and execute (`x`).
- `ls -l` shows them as ten characters, for example `-rw-r--r--`: the first is the file type, then three sets of three.
- **Symbolic mode** changes only what you name. `chmod a+rx` adds `r` and `x` for all (`a` = `u` + `g` + `o`) and keeps every other bit.
- **Numeric mode** sets all bits at once. `chmod 755` means `rwxr-xr-x`. It also overwrites the other bits, so use it only when you want that.
- A shell script needs **read as well as execute** permission for whoever runs it directly, because the shell must read it. With `--x--x--x` (`111`) other users get `Permission denied`. The lab checks this too.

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

Example before the change: `---x--x--x` (`111`) or `-rw-r--r--`. Either way, at least one set is missing `r` or `x`.

### 3. Add read and execute permission for everyone

```bash
sudo chmod a+rx /tmp/xfusioncorp.sh
```

### 4. Verify the result

```bash
ls -l /tmp/xfusioncorp.sh
```

Expected: `r` and `x` in all three sets, for example `-rwxr-xr-x`.

Run it as a different user to confirm:

```bash
sudo -u nobody /tmp/xfusioncorp.sh
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `chmod a+rx` | `file` module with `mode: a+rx` |
| `ls -l` | `stat` module |
| Reading the result yourself | `assert` on `rusr`, `rgrp`, `roth`, `xusr`, `xgrp`, `xoth` |

- `hosts: "{{ target | default('stapp02') }}"` runs on `stapp02` unless you pass `-e target=<server>`.
- `file` is idempotent: if `r` and `x` are already set for everyone, nothing changes.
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

Or with one command (from the repository folder):

```bash
scripts/run.sh 4              # default server: stapp02
scripts/run.sh 4 stapp01      # another server
make day4 SERVER=stapp01
```

`PLAY RECAP` should show `failed=0`. A second run shows `changed=0`.

## Check yourself

1. What is the difference between `chmod a+rx` and `chmod 755`?
2. Why can a script with `--x--x--x` still fail for other users?
3. Why does the playbook not need a restart or handler?

<details markdown="1">
<summary>Answers</summary>

1. `a+rx` only adds `r` and `x` and keeps the other bits. `755` sets all nine bits.
2. A script must be readable by whoever runs it directly, because the shell reads it.
3. Permissions apply immediately; no service has to reload anything.

</details>
<!-- {% endraw %} -->
