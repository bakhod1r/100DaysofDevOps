<!-- {% raw %} -->
# Day 7: Linux SSH authentication

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

The task covers **all three app servers**: `stapp01` (`tony`), `stapp02` (`steve`), `stapp03` (`banner`). Do it **on the jump host as `thor`**.

## Theory

- Key login uses a **key pair**: the private key (`~/.ssh/id_ed25519`) stays on the client, the public key (`id_ed25519.pub`) goes into `~/.ssh/authorized_keys` on the server.
- The server proves nothing with a password: the client proves it owns the private key.
- `ssh-copy-id` appends your public key to the remote `authorized_keys` and fixes permissions.
- Permissions matter: `~/.ssh` must be `700`, `authorized_keys` must be `600`, or sshd ignores them.
- `-N ""` makes a key with no passphrase. Scripts need that, since nobody can type it.

## Part 1: Without Ansible (manual)

### 1. Generate a key as thor (jump host)

```bash
ssh-keygen -t ed25519
```

Press Enter for all questions. Skip this if `~/.ssh/id_ed25519` already exists.

### 2. Copy the key to each app server

```bash
ssh-copy-id tony@stapp01
ssh-copy-id steve@stapp02
ssh-copy-id banner@stapp03
```

Type `yes` for the host key and enter each user's password once.

### 3. Verify the result

```bash
ssh tony@stapp01 hostname
ssh steve@stapp02 hostname
ssh banner@stapp03 hostname
```

Expected: the hostname, with **no password prompt**.

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `ssh-keygen` | `command` with `creates:` (skips if the key exists) |
| `ssh-copy-id` | `lineinfile` adds the public key to `~/.ssh/authorized_keys` |
| `ssh host hostname` | `command` with `BatchMode=yes -o PasswordAuthentication=no` |

- The first play runs on `localhost` (the controller), the second on the app servers over the password in `.env`, the third on `localhost` again to test.
- The second play has **no `become`**: the key must go into the sudo user's own `~/.ssh`, not root's.
- `lineinfile` matches the whole line, so a second run adds nothing.
- `PasswordAuthentication=no` makes the test fail if the key does not work, instead of asking for a password.

### Run it

On the jump host as `thor` (Ansible and `sshpass` installed):

```bash
set -a; source .env; set +a
cd Day7/ansible
ansible-playbook playbook.yml
```

Or with one command:

```bash
scripts/run.sh 7              # all app servers
scripts/run.sh 7 stapp01      # one server
make day7
make bash7
```

`PLAY RECAP` shows `failed=0`. A second run shows `changed=0`.

## Check yourself

1. Which key goes to the server, and which stays?
2. Why must `authorized_keys` be `600`?
3. Why does the playbook skip `become` on the app servers?

<details markdown="1">
<summary>Answers</summary>

1. The public key goes to the server, the private key stays on the jump host.
2. sshd refuses a file other users can write, since they could add their own key.
3. With `become` the key would land in root's home, but the scripts log in as `tony`, `steve` and `banner`.

</details>
<!-- {% endraw %} -->
