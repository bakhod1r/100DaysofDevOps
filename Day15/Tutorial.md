<!-- {% raw %} -->
# Day 15: Setup SSL for Nginx

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

On App Server 2 (`stapp02`): nginx with HTTPS, using the certificate and key from `/tmp`, and a page that says `Welcome!`.

## Theory

- HTTPS needs two files: the **certificate** (public) and the **key** (secret).
- `/tmp` is cleaned and open to all users. The usual place on RHEL-like systems:

| File | Place | Mode |
|---|---|---|
| `nautilus.crt` | `/etc/pki/tls/certs/` | `644` |
| `nautilus.key` | `/etc/pki/tls/private/` | `600` |

- nginx reads every `/etc/nginx/conf.d/*.conf`. A new file there adds a server; `nginx.conf` stays untouched.
- `listen 443 ssl;` turns on HTTPS. `ssl_certificate` and `ssl_certificate_key` name the two files.
- Document root of the nginx package: `/usr/share/nginx/html`.
- The certificate is self signed, so `curl` needs `-k` (do not verify).

## Part 1: Without Ansible (manual)

From the jump host: `ssh steve@stapp02`

### 1. Install nginx

```bash
sudo yum install -y nginx
```

### 2. Move the certificate and the key

```bash
sudo mv /tmp/nautilus.crt /etc/pki/tls/certs/nautilus.crt
sudo mv /tmp/nautilus.key /etc/pki/tls/private/nautilus.key
sudo chown root:root /etc/pki/tls/certs/nautilus.crt /etc/pki/tls/private/nautilus.key
sudo chmod 644 /etc/pki/tls/certs/nautilus.crt
sudo chmod 600 /etc/pki/tls/private/nautilus.key
```

### 3. Add the HTTPS server

```bash
sudo tee /etc/nginx/conf.d/nautilus-ssl.conf >/dev/null <<'CONF'
server {
    listen 443 ssl;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    ssl_certificate /etc/pki/tls/certs/nautilus.crt;
    ssl_certificate_key /etc/pki/tls/private/nautilus.key;
}
CONF
```

### 4. Create the page

```bash
echo 'Welcome!' | sudo tee /usr/share/nginx/html/index.html
```

### 5. Start

```bash
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx
```

### 6. Verify (from the jump host)

```bash
curl -Ik https://stapp02/      # HTTP/1.1 200 OK
curl -k https://stapp02/       # Welcome!
```

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install` | `package` |
| `mv` | `command: mv` with `removes:` (skipped on a rerun) |
| `chown`, `chmod` | `file` |
| `tee` the config | `copy` with `content` |
| `echo > index.html` | `copy` with `content` |
| `nginx -t` | `command` |
| `systemctl` | `service`, restarted only when the config or the files changed |
| `curl -k` | `uri` with `validate_certs: false`, on `localhost` |

### Run it

```bash
make day15
make bash15
make day15 SERVER=stapp01      # another server
```

## Check yourself

1. Why is the key `600` and the certificate `644`?
2. What does `-k` do in `curl -Ik`?
3. Why a new file in `conf.d`, not an edit of `nginx.conf`?

<details markdown="1">
<summary>Answers</summary>

1. The key is the secret: who has it can pretend to be the server. The certificate is public; every client gets it.
2. It skips the certificate check. A self signed certificate is not signed by a known authority, so the check fails without `-k`.
3. The package file stays as it is, the change is one small file, and a rerun writes the same file again.

</details>
<!-- {% endraw %} -->
