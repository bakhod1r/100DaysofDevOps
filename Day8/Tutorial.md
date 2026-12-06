<!-- {% raw %} -->
# Day 8: Install Ansible

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Do it **on the jump host as `thor`**. No app server is involved.

## Theory

- `pip3 install` as a normal user installs into `~/.local`, so only that user sees `ansible`.
- With `sudo`, pip installs into the system site-packages and `/usr/local/bin`, so **all users** get the command. That is what "globally" means here.
- `ansible==4.8.0` pins the **community package**. It bundles `ansible-core` 2.11 and a set of collections. `ansible-core` alone is a different package with a different version number.
- Use `pip3`, not `yum` or `dnf`: the task says `pip3` only.

## Part 1: Without Ansible (manual)

### 1. Install the pinned version

```bash
sudo pip3 install ansible==4.8.0
```

### 2. Verify the result

```bash
pip3 show ansible          # Version: 4.8.0
ansible --version          # ansible [core 2.11.x]
which ansible              # /usr/local/bin/ansible
```

Check another user sees it too: `sudo -u tony ansible --version` (any other user works).

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `sudo pip3 install ansible==4.8.0` | `pip` module with `version` and `executable: pip3`, under `become` |
| `pip3 show ansible` | `command` plus `assert` on `Version: 4.8.0` |
| `ansible --version` | `command` |

- The play targets `localhost` over a local connection: the jump host installs onto itself.
- `become: true` is what makes the install global.
- The `pip` module is idempotent: a second run shows `changed=0`.

### Run it

This needs an `ansible-playbook` already present, so use it to reinstall or pin a version:

```bash
cd Day8/ansible
ansible-playbook playbook.yml
```

Or with one command:

```bash
scripts/run.sh 8
make day8
make bash8      # the pure pip3 solution, works on a clean host
```

On a clean jump host use the Bash script: it needs only `pip3`.

## Check yourself

1. Why `sudo pip3` and not `pip3`?
2. What is the difference between the `ansible` and `ansible-core` packages?
3. Why does the playbook run on `localhost`?

<details markdown="1">
<summary>Answers</summary>

1. Without `sudo` the package goes into the user's `~/.local`, so other users do not get the command.
2. `ansible` is the community bundle (core plus collections), `ansible-core` is only the engine. `ansible==4.8.0` brings `ansible-core` 2.11.
3. The jump host is the controller: the software must be installed on it, not on the app servers.

</details>
<!-- {% endraw %} -->
