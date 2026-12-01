# 100 Days of DevOps

KodeKloud tasks: first by hand, then with Ansible.

| Day | Topic | Task | Tutorial | Playbook | Script |
|---|---|---|---|---|---|
| 1 | Non-interactive shell user | [Puzzle](Day1/Puzzle.md) | [Tutorial](Day1/Tutorial.md) | [playbook.yml](Day1/ansible/playbook.yml) | [script.sh](Day1/script/script.sh) |
| 2 | Temporary user | [Puzzle](Day2/Puzzle.md) | [Tutorial](Day2/Tutorial.md) | [playbook.yml](Day2/ansible/playbook.yml) | [script.sh](Day2/script/script.sh) |
| 3 | Disable SSH root login | [Puzzle](Day3/Puzzle.md) | [Tutorial](Day3/Tutorial.md) | [playbook.yml](Day3/ansible/playbook.yml) | [script.sh](Day3/script/script.sh) |

## Setup

Create `.env` from `.env.example` and fill in the values. Never commit `.env`.

## Make

```bash
make help
make day1 SERVER=stapp01 NAME=<user>
```

## One command

`scripts/run.sh` installs Ansible and `sshpass`, loads `.env`, pings the servers and runs the playbook.

```bash
scripts/run.sh 1 <server> <user>
scripts/run.sh 2 <server> <user> <YYYY-MM-DD>
scripts/run.sh 3
```

## Bash scripts

The option without Ansible. Run them from the jump host (`sshpass` and `.env` required).

```bash
Day1/script/script.sh <server> <user>
Day2/script/script.sh <server> <user> <YYYY-MM-DD>
Day3/script/script.sh
```
