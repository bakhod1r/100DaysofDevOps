<p align="center">
  <a href="https://kodekloud.com">
    <img src="https://github.com/kodekloudhub.png?size=200" alt="KodeKloud logo" width="120">
  </a>
</p>

# 🚀 100 Days of DevOps

[![Deploy Pages](https://github.com/bakhod1r/100DaysofDevOps/actions/workflows/pages.yml/badge.svg)](https://github.com/bakhod1r/100DaysofDevOps/actions/workflows/pages.yml)
![Progress](https://img.shields.io/badge/progress-9%2F100-blue)
![KodeKloud](https://img.shields.io/badge/platform-KodeKloud-6f42c1)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?logo=ansible&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white)

☁️ KodeKloud tasks, solved three ways: ✋ by hand, 🐚 with Bash and 🤖 with Ansible.

## 📊 Status

`█████████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░` solutions written for **9 of 100** days

| Day | Topic | Status | Task | Tutorial | Ansible | Bash |
|:---:|---|:---:|:---:|:---:|:---:|:---:|
| 1 | 👤 Non-interactive shell user | 🟡 Ready | [🧩](Day1/Puzzle.md) | [📘](Day1/Tutorial.md) | [🤖](Day1/ansible/playbook.yml) | [🐚](Day1/script/script.sh) |
| 2 | ⏳ Temporary user | 🟡 Ready | [🧩](Day2/Puzzle.md) | [📘](Day2/Tutorial.md) | [🤖](Day2/ansible/playbook.yml) | [🐚](Day2/script/script.sh) |
| 3 | 🔒 Disable SSH root login | 🟡 Ready | [🧩](Day3/Puzzle.md) | [📘](Day3/Tutorial.md) | [🤖](Day3/ansible/playbook.yml) | [🐚](Day3/script/script.sh) |
| 4 | ▶️ Executable script permissions | 🟡 Ready | [🧩](Day4/Puzzle.md) | [📘](Day4/Tutorial.md) | [🤖](Day4/ansible/playbook.yml) | [🐚](Day4/script/script.sh) |
| 5 | 🛡️ Disable SELinux | 🟡 Ready | [🧩](Day5/Puzzle.md) | [📘](Day5/Tutorial.md) | [🤖](Day5/ansible/playbook.yml) | [🐚](Day5/script/script.sh) |
| 6 | ⏰ Cron job | 🟡 Ready | [🧩](Day6/Puzzle.md) | [📘](Day6/Tutorial.md) | [🤖](Day6/ansible/playbook.yml) | [🐚](Day6/script/script.sh) |
| 7 | 🔑 Password-less SSH | 🟡 Ready | [🧩](Day7/Puzzle.md) | [📘](Day7/Tutorial.md) | [🤖](Day7/ansible/playbook.yml) | [🐚](Day7/script/script.sh) |
| 8 | 📦 Install Ansible | 🟡 Ready | [🧩](Day8/Puzzle.md) | [📘](Day8/Tutorial.md) | [🤖](Day8/ansible/playbook.yml) | [🐚](Day8/script/script.sh) |
| 9 | 🗄️ MariaDB troubleshooting | 🟡 Ready | [🧩](Day9/Puzzle.md) | [📘](Day9/Tutorial.md) | [🤖](Day9/ansible/playbook.yml) | [🐚](Day9/script/script.sh) |
| 10 | 🗜️ Archive script with scp | 🟡 Ready | [🧩](Day10/Puzzle.md) | [📘](Day10/Tutorial.md) | [🤖](Day10/ansible/playbook.yml) | [🐚](Day10/script/script.sh) |
| 11 | 🐱 Tomcat on port 3000 | 🟡 Ready | [🧩](Day11/Puzzle.md) | [📘](Day11/Tutorial.md) | [🤖](Day11/ansible/playbook.yml) | [🐚](Day11/script/script.sh) |
| 12 | 🌐 Apache port 3003 unreachable | 🟡 Ready | [🧩](Day12/Puzzle.md) | [📘](Day12/Tutorial.md) | [🤖](Day12/ansible/playbook.yml) | [🐚](Day12/script/script.sh) |
| 13 | 🧱 iptables: port only for LBR | 🟡 Ready | [🧩](Day13/Puzzle.md) | [📘](Day13/Tutorial.md) | [🤖](Day13/ansible/playbook.yml) | [🐚](Day13/script/script.sh) |
| 14 | 🩺 Apache down: port 5004 taken | 🟡 Ready | [🧩](Day14/Puzzle.md) | [📘](Day14/Tutorial.md) | [🤖](Day14/ansible/playbook.yml) | [🐚](Day14/script/script.sh) |
| 15 | 🔐 Nginx with SSL | 🟡 Ready | [🧩](Day15/Puzzle.md) | [📘](Day15/Tutorial.md) | [🤖](Day15/ansible/playbook.yml) | [🐚](Day15/script/script.sh) |

**Legend:** ✅ passed in the KodeKloud lab · 🟡 solution ready, not yet confirmed in the lab · ⬜ not started

## ⚙️ Setup

Create `.env` from `.env.example` and fill in the values.

```bash
cp .env.example .env
chmod 600 .env
```

> 🔐 Never commit `.env`.

## ⚡ One command

`scripts/run.sh` installs Ansible and `sshpass`, loads `.env`, pings the servers and runs the playbook.

```bash
scripts/run.sh 1 <server> <user>
scripts/run.sh 2 <server> <user> <YYYY-MM-DD>
scripts/run.sh 3
scripts/run.sh 4 [server]      # default stapp02
scripts/run.sh 5 [server]      # default stapp02
scripts/run.sh 6 [server]      # default all app servers
scripts/run.sh 7 [server]      # default all app servers
scripts/run.sh 8               # jump host only
scripts/run.sh 9               # database server (stdb01)
```

## 🛠️ Make

```bash
make help
make day1 SERVER=stapp01 NAME=<user>    # Ansible
make bash1 SERVER=stapp01 NAME=<user>   # Bash
make day5 SERVER=stapp01                # tasks with a default server
```

## 🐚 Bash scripts

The option without Ansible. Run them from the jump host (`sshpass` and `.env` required).

```bash
Day1/script/script.sh <server> <user>
Day2/script/script.sh <server> <user> <YYYY-MM-DD>
Day3/script/script.sh
Day4/script/script.sh [server]
Day5/script/script.sh [server]
Day6/script/script.sh [server]
Day7/script/script.sh [server]
Day8/script/script.sh
Day9/script/script.sh
Day10/script/script.sh
Day11/script/script.sh [server] [port]
Day12/script/script.sh [server] [port]
Day13/script/script.sh [server] [port]
Day14/script/script.sh [server] [port]
Day15/script/script.sh [server]            # default stapp02
```

## 📁 Structure

```
DayN/
├── Puzzle.md          # task
├── Tutorial.md        # explanation
├── ansible/           # playbook, inventory, config
└── script/script.sh   # Bash solution
scripts/               # shared: run.sh, lib.sh
```
