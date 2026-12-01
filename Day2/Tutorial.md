<!-- {% raw %} -->
# Day 2: Create a temporary user with an expiry date

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Replace `<user>`, `<server>` and `<YYYY-MM-DD>` with the values from your lab.

## Theory

- After the **account expiry date** passes, the user cannot log in. The user and their files are not deleted.
- The date is stored in `/etc/shadow` as the number of days since 1970-01-01.
- This is not the same as password expiry.
- Usernames are normally written in lowercase.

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

### 3. Create the user with an expiry date

```bash
sudo useradd -e <YYYY-MM-DD> <user>
```

`-e` sets the account expiry date.

If the user already exists:

```bash
sudo usermod -e <YYYY-MM-DD> <user>
```

### 4. Verify the result

```bash
sudo chage -l <user>
```

The `Account expires` line should show the date you set.

The raw value in `/etc/shadow` (column 8):

```bash
sudo getent shadow <user> | cut -d: -f8
```

## Part 2: With Ansible

### Playbook explained

| Part | Meaning |
|---|---|
| `hosts: "{{ target \| mandatory }}"` | The server is passed with `-e target=...` |
| `become: true` | Tasks run through `sudo` |
| `ansible.builtin.user` with `expires` | Replaces `useradd -e` |
| `command: chage -l` | Reads the result; `changed_when: false` marks it as read-only |
| `ansible.builtin.debug` | Prints the result |

`expires` expects **epoch seconds**, not a date string. The playbook converts `YYYY-MM-DD` for you. It uses 12:00 UTC, so a time zone difference does not shift the date.

### Run it

From the repository folder (Ansible and `sshpass` must be installed):

```bash
set -a; source .env; set +a
cd Day2/ansible
ansible <server> -m ping
ansible-playbook playbook.yml -e target=<server> -e username=<user> -e expiry=<YYYY-MM-DD> --syntax-check
ansible-playbook playbook.yml -e target=<server> -e username=<user> -e expiry=<YYYY-MM-DD>
```

`PLAY RECAP` should show `failed=0`, and `Account expires` should show the correct date.

Or with one command (from the repository folder): `scripts/run.sh 2 <server> <user> <YYYY-MM-DD>`.
<!-- {% endraw %} -->
