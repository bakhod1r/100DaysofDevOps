<!-- {% raw %} -->
# Day 10: Bash script to archive website media

[Home](../README.md) · [Puzzle](Puzzle.md) · [media_archive.sh](media_archive.sh) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Two servers: **App Server 1** (`stapp01`, user `tony`) makes the archive, the **storage server** (`ststor01`, user `natasha`) keeps a copy.

## Theory

| Need | Tool |
|---|---|
| zip a folder | `zip -r <archive> <folder>` |
| copy to another server | `scp <file> natasha@ststor01:/archives/` |
| copy without a password | SSH key of `tony`, listed in `natasha`'s `~/.ssh/authorized_keys` |
| no prompt about an unknown host | storage host key in `tony`'s `~/.ssh/known_hosts` |

Traps:

- The check runs the script **as tony**. The key must belong to tony, not to root or thor.
- No `sudo` in the script, so tony needs write access to `/archives` on both servers.
- `zip` goes in by hand, once, outside the script.
- On a second run, `zip -r` adds to the old archive. `-FS` makes it match the folder.

## Part 1: Without Ansible (manual)

### 1. Install zip on App Server 1

```bash
ssh tony@stapp01
sudo yum install -y zip
```

### 2. Make the key as tony and send it to natasha

```bash
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
ssh-copy-id natasha@ststor01      # asks natasha's password once
ssh natasha@ststor01 hostname     # no password now
```

### 3. Write the script

```bash
vi /scripts/media_archive.sh
```

Content: [media_archive.sh](media_archive.sh).

```bash
chmod 755 /scripts/media_archive.sh
```

If tony cannot write to `/scripts` or `/archives`: `sudo chown tony:tony /scripts /archives`.

### 4. Run and verify

```bash
/scripts/media_archive.sh
ls -l /archives/xfusioncorp_media.zip
ssh natasha@ststor01 ls -l /archives/xfusioncorp_media.zip
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install zip` | `package` with `become: true` |
| `ssh-keygen` | `command` with `creates:`, so an existing key stays |
| `ssh-copy-id` | `slurp` the key on stapp01, `lineinfile` into authorized_keys on ststor01 |
| first-time host prompt | `ssh-keyscan` into known_hosts |
| `vi` + `chmod` | `copy` with `mode: "0755"` |
| run as tony | `command` without `become` |

Plays switch between the two hosts; `hostvars['stapp01'].pubkey` carries the key across.

### Run it

```bash
scripts/run.sh 10
make day10
make bash10
```

## Check yourself

1. Why must the key be tony's and not thor's?
2. Why `BatchMode=yes` in the `scp` line?
3. Why is `sudo` not needed in the script?

<details markdown="1">
<summary>Answers</summary>

1. The check runs the script as tony. SSH uses the key of the user who runs it.
2. If the key fails, scp stops with an error instead of waiting for a password forever.
3. tony owns `/archives` and `/scripts`, and the media folder is readable by everyone.

</details>
<!-- {% endraw %} -->
