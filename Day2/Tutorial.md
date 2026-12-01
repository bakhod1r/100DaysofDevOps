<!-- {% raw %} -->
# Day 2: Muddatli (vaqtinchalik) user yaratish

`<user>`, `<server>` va `<YYYY-MM-DD>` o'rniga lab'ingizdagi qiymatlarni yozing.

## Nazariya

- **Account expiry date** o'tgach, user tizimga kira olmaydi. User va uning fayllari o'chmaydi.
- Sana `/etc/shadow` faylida 1970-01-01 dan beri o'tgan kunlar soni sifatida saqlanadi.
- Bu parol muddati (password expiry) bilan bir narsa emas.
- User nomini odatda kichik harflar bilan yozing.

## 1-qism: Ansible'siz (qo'lda)

### 1. Serverga ulaning

Jump host'dan:

```bash
ssh <ssh_user>@<server>
```

SSH user va parol `.env` faylida turadi.

### 2. User bor-yo'qligini tekshiring

```bash
id <user>
```

### 3. Muddatli user yarating

```bash
sudo useradd -e <YYYY-MM-DD> <user>
```

`-e` account tugash sanasini belgilaydi.

User allaqachon bor bo'lsa:

```bash
sudo usermod -e <YYYY-MM-DD> <user>
```

### 4. Natijani tekshiring

```bash
sudo chage -l <user>
```

`Account expires` qatorida siz bergan sana turishi kerak.

`/etc/shadow` dagi xom qiymat (8-ustun):

```bash
sudo getent shadow <user> | cut -d: -f8
```

## 2-qism: Ansible bilan

### Playbook tushuntirishi

| Qism | Ma'nosi |
|---|---|
| `hosts: "{{ target \| mandatory }}"` | Server `-e target=...` bilan beriladi |
| `become: true` | Task'lar `sudo` orqali bajariladi |
| `ansible.builtin.user` va `expires` | `useradd -e` o'rnini bosadi |
| `command: chage -l` | Natijani o'qiydi; `changed_when: false` o'zgarish yo'qligini bildiradi |
| `ansible.builtin.debug` | Natijani ekranga chiqaradi |

`expires` sana matnini emas, **epoch sekundlarini** kutadi. Playbook `YYYY-MM-DD` ni o'zi aylantiradi. Soat 12:00 UTC tanlangan, shunda time zone farqi sanani surib yubormaydi.

### Ishga tushirish

Repo papkasidan (Ansible va `sshpass` o'rnatilgan bo'lishi kerak):

```bash
set -a; source .env; set +a
cd Day2/ansible
ansible <server> -m ping
ansible-playbook playbook.yml -e target=<server> -e username=<user> -e expiry=<YYYY-MM-DD> --syntax-check
ansible-playbook playbook.yml -e target=<server> -e username=<user> -e expiry=<YYYY-MM-DD>
```

`PLAY RECAP` da `failed=0` bo'lishi va `Account expires` to'g'ri sanani ko'rsatishi kerak.
<!-- {% endraw %} -->
