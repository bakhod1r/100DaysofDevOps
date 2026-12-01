# 100 Days of DevOps

KodeKloud topshiriqlari: avval qo'lda, keyin Ansible bilan.

| Day | Mavzu | Task | Tutorial | Playbook |
|---|---|---|---|---|
| 1 | Non-interactive shell user | [Puzzle](Day1/Puzzle.md) | [Tutorial](Day1/Tutorial.md) | [playbook.yml](Day1/ansible/playbook.yml) |
| 2 | Muddatli user | [Puzzle](Day2/Puzzle.md) | [Tutorial](Day2/Tutorial.md) | [playbook.yml](Day2/ansible/playbook.yml) |
| 3 | SSH root login'ni o'chirish | [Puzzle](Day3/Puzzle.md) | - | [playbook.yml](Day3/ansible/playbook.yml) |

## Sozlash

`.env.example` dan `.env` yarating va qiymatlarni to'ldiring. `.env` git'ga qo'shilmaydi.

## Make

```bash
make help
make day1 SERVER=stapp01 NAME=<user>
```

## Bitta buyruq bilan

`run.sh` Ansible va `sshpass` ni o'rnatadi, `.env` ni yuklaydi, ping qiladi va playbook'ni ishga tushiradi.

```bash
./run.sh 1 <server> <user>
./run.sh 2 <server> <user> <YYYY-MM-DD>
./run.sh 3
```

## Bash scriptlar

Ansible'siz variant. Jump host'dan ishga tushiriladi (`sshpass` va `.env` kerak).

```bash
scripts/day1.sh <server> <user>
scripts/day2.sh <server> <user> <YYYY-MM-DD>
scripts/day3.sh
```
