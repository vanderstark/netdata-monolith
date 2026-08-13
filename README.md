# 📈 Netdata (Native/Monolith) — Server Monitoring

**Panduan setup Netdata monitoring native (tanpa Docker) di Ubuntu 24.04.** Menggunakan installer resmi Netdata kickstart + systemd service.

> 💡 Ideal untuk **Datacenter 170 server** — server pusat + 170 server target via **streaming agent** (parent + child).

---

## 📂 Struktur Repo

```
netdata-monolith/
├── README.md
├── TUTORIAL.md
├── provisioning/
│   └── stream.conf           # Template stream config (parent)
└── scripts/
    ├── setup-netdata.sh      # 🅰️ Install Netdata native di server pusat
    ├── install-agent.sh      # 🅱️ Install agent di 1 server target
    ├── deploy-bulk.sh        # Deploy agent ke banyak server (parent→target)
    └── servers.txt.example   # Template daftar IP server target
```

---

## 🚀 Quick Start (Server Pusat / Parent)

```bash
cd netdata-monolith

# Install Netdata native
chmod +x scripts/setup-netdata.sh
./scripts/setup-netdata.sh

# Akses UI:
# http://localhost:19999
```

> Buka firewall: `sudo ufw allow 19999/tcp`
> Dapatkan API key untuk agent: `http://SERVER_PUSAS:19999` → ⚙️ → API Keys

---

## 🔌 Agent Deployment (170 Server Target)

### Deploy ke 1 server:
```bash
export PARENT_URL=http://10.0.0.5:19999
export API_KEY=your_api_key_here

cd netdata-monolith/scripts
chmod +x install-agent.sh
./install-agent.sh "$PARENT_URL" "$API_KEY" 10.0.1.10
```

### Deploy ke banyak server (bulk):
```bash
cp servers.txt.example servers.txt
nano servers.txt        # isi IP semua 170 server

chmod +x deploy-bulk.sh
./deploy-bulk.sh servers.txt
```

---

## 🔗 Referensi

- [Netdata Native Installation](https://learn.netdata.cloud/docs/agent/quick-start)
- [Streaming Setup Guide](https://learn.netdata.cloud/docs/agent/streaming)
- [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official)

---

## 🔗 Repo Terkait

| Repo | Deskripsi |
|------|-----------|
| [loki-logging-*](https://github.com/vanderstark/loki-logging-docker) | Centralized log |
| [prometheus-grafana-*](https://github.com/vanderstark/prometheus-grafana-docker) | Metrics monitoring |
| [uptime-kuma-*](https://github.com/vanderstark/uptime-kuma-*) | Uptime check |
| [netdata-docker](https://github.com/vanderstark/netdata-docker) | Netdata (Docker — versi ini) |
| [hermes-skills-backup](https://github.com/vanderstark/hermes-skills-backup) | Skill backup