<!-- {% raw %} -->
# Day 1: Non-interactive shell bilan user yaratish

`<user>` va `<server>` o'rniga lab'ingizdagi qiymatlarni yozing.

## Nazariya

- **Shell** user login qilganda ishga tushadigan dastur. U `/etc/passwd` faylining oxirgi ustunida yoziladi.
- **Non-interactive shell** (`/sbin/nologin`) terminal sessiyasiga ruxsat bermaydi.
- Bunday user servislar uchun ishlatiladi: backup agent, monitoring, web server.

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

`no such user` chiqsa, user hali yo'q.

### 3. User yarating

```bash
sudo useradd -s /sbin/nologin <user>
```

- `sudo`: root huquqi bilan bajaradi.
- `useradd`: yangi user yaratadi.
- `-s`: login shell'ni belgilaydi.

User allaqachon bor bo'lsa, faqat shell'ni o'zgartiring:

```bash
sudo usermod -s /sbin/nologin <user>
```

### 4. Natijani tekshiring

```bash
getent passwd <user>
```

Kutilgan ko'rinish (raqamlar boshqacha bo'lishi mumkin):

```
<user>:x:1002:1002::/home/<user>:/sbin/nologin
```

Login rad etilishini sinang:

```bash
sudo su - <user>
```

Kutilgan xabar: `This account is currently not available.`

## 2-qism: Ansible bilan

Qo'lda har bir serverga ulanish kerak. Ansible buni bitta mashinadan bajaradi. U kerakli holatni tasvirlaydi, shuning uchun qayta ishga tushirsangiz ortiqcha o'zgarish qilmaydi (idempotentlik).

### Fayllar

| Fayl | Vazifasi |
|---|---|
| `ansible/ansible.cfg` | Sozlamalar: inventory fayli, host key tekshiruvi |
| `ansible/inventory.ini` | Serverlar ro'yxati; login va parol environment'dan olinadi |
| `ansible/playbook.yml` | Bajariladigan task'lar |

### Playbook tushuntirishi

| Qism | Ma'nosi |
|---|---|
| `hosts: "{{ target \| mandatory }}"` | Server `-e target=...` bilan beriladi; berilmasa xato chiqadi |
| `become: true` | Task'lar `sudo` orqali bajariladi |
| `ansible.builtin.user` | `useradd` / `usermod` o'rnini bosadi |
| `ansible.builtin.getent` | `getent passwd` o'rnini bosadi |
| `ansible.builtin.assert` | Shell to'g'ri ekanini tekshiradi |

### Ishga tushirish

Repo papkasidan (Ansible va `sshpass` o'rnatilgan bo'lishi kerak):

```bash
set -a; source .env; set +a
cd Day1/ansible
ansible <server> -m ping
ansible-playbook playbook.yml -e target=<server> -e username=<user> --syntax-check
ansible-playbook playbook.yml -e target=<server> -e username=<user>
```

Oxirida `PLAY RECAP` qatorida `failed=0` bo'lishi kerak. Playbook'ni ikkinchi marta ishga tushirsangiz, `changed=0` chiqadi.
<!-- {% endraw %} -->
