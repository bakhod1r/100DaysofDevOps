<!-- {% raw %} -->
# Day 1: Create a user with a non-interactive shell

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Replace `<user>` and `<server>` with the values from your lab.

## Theory

- A **shell** is the program that starts when a user logs in. It is set in the last column of `/etc/passwd`.
- A **non-interactive shell** (`/sbin/nologin`) does not allow a terminal session.
- Such users are used for services: backup agents, monitoring, web servers.

## Part 1: Without Ansible (manual)

### 1. Connect to the server

From the jump host:

```bash
ssh <ssh_user>@<server>
```

The SSH user and password are in the `.env` file.

### 2. Check whether the user exists

```bash
id <user>
```

`no such user` means the user does not exist yet.

### 3. Create the user

```bash
sudo useradd -s /sbin/nologin <user>
```

- `sudo`: runs the command as root.
- `useradd`: creates a new user.
- `-s`: sets the login shell.

If the user already exists, change only the shell:

```bash
sudo usermod -s /sbin/nologin <user>
```

### 4. Verify the result

```bash
getent passwd <user>
```

Expected output (the numbers may differ):

```
<user>:x:1002:1002::/home/<user>:/sbin/nologin
```

Confirm that login is refused:

```bash
sudo su - <user>
```

Expected message: `This account is currently not available.`

## Part 2: With Ansible

By hand, you have to connect to each server. Ansible does this from one machine. You describe the desired state, so running it again makes no extra changes (idempotency).

### Files

| File | Purpose |
|---|---|
| `ansible/ansible.cfg` | Settings: inventory file, host key checking |
| `ansible/inventory.ini` | Server list; user and password come from the environment |
| `ansible/playbook.yml` | The tasks to run |

### Playbook explained

| Part | Meaning |
|---|---|
| `hosts: "{{ target \| mandatory }}"` | The server is passed with `-e target=...`; the play fails without it |
| `become: true` | Tasks run through `sudo` |
| `ansible.builtin.user` | Replaces `useradd` / `usermod` |
| `ansible.builtin.getent` | Replaces `getent passwd` |
| `ansible.builtin.assert` | Checks that the shell is correct |

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day1/ansible
ansible <server> -m ping
ansible-playbook playbook.yml -e target=<server> -e username=<user> --syntax-check
ansible-playbook playbook.yml -e target=<server> -e username=<user>
```

The `PLAY RECAP` line should end with `failed=0`. A second run shows `changed=0`.

Or with one command (from the repository folder): `scripts/run.sh 1 <server> <user>`.
<!-- {% endraw %} -->
