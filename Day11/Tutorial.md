<!-- {% raw %} -->
# Day 11: Install and configure Tomcat server

[Home](../README.md) · [Puzzle](Puzzle.md) · [Playbook](ansible/playbook.yml) · [Script](script/script.sh)

Work on **App Server 3** (`stapp03`, user `banner`). `ROOT.war` is in `/tmp` on the **jump host**.

## Theory

| Thing | Where (tomcat package) |
|---|---|
| config | `/etc/tomcat/server.xml` |
| apps | `/var/lib/tomcat/webapps` |
| logs | `/var/log/tomcat/` |
| service | `systemctl ... tomcat` |

- The HTTP port is in the `<Connector port="8080" ...>` line of `server.xml`.
- A war named `ROOT.war` is served at `/`, not at `/ROOT`. That is why the base URL works.
- If a `ROOT` folder already exists in `webapps`, tomcat serves the folder and ignores the new war. Move it away first.

## Part 1: Without Ansible (manual)

### 1. Copy the war from the jump host

```bash
scp /tmp/ROOT.war banner@stapp03:/tmp/
ssh banner@stapp03
```

### 2. Install tomcat and change the port

```bash
sudo yum install -y tomcat
sudo sed -i 's/port="8080"/port="3000"/' /etc/tomcat/server.xml
grep 'port="3000"' /etc/tomcat/server.xml
```

### 3. Deploy and start

```bash
sudo cp /tmp/ROOT.war /var/lib/tomcat/webapps/
sudo systemctl enable --now tomcat
```

### 4. Verify (from the jump host)

```bash
curl http://stapp03:3000
```

Tomcat needs a few seconds to unpack the war. If it fails: `sudo tail -50 /var/log/tomcat/catalina.*.log`.

## Part 2: With Ansible

| Manual | In the playbook |
|---|---|
| `yum install tomcat` | `package` |
| `sed` on server.xml | `replace` |
| `scp` + `cp` the war | `copy` (src is on the jump host) |
| restart after changes | `handlers`, run only when something changed |
| `curl` | `uri` on localhost with `until` / `retries` |

### Run it

```bash
scripts/run.sh 11
make day11
make bash11
```

## Check yourself

1. Why does `ROOT.war` show on `/` and not on `/ROOT`?
2. Why is the restart a handler and not a task?
3. Why does the check retry instead of calling curl once?

<details markdown="1">
<summary>Answers</summary>

1. Tomcat maps the app named `ROOT` to the empty context path.
2. A handler runs only if the port or the war changed, so a second run restarts nothing.
3. Tomcat unpacks the war after the start, so the first seconds can return an error.

</details>
<!-- {% endraw %} -->
