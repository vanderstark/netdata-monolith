# 📈 Netdata (Native/Monolith) — Tutorial

> 📚 **2 Versi:** 🅰️ Otomatis (script) | 🅱️ Manual (step-by-step) — **bahasa Indonesia**, perintah **English**

---

## 📖 Daftar Isi

1. [Arsitektur](#-arsitektur)
2. [Prasyarat](#-prasyarat)
3. [🅰️ Install Netdata di Server Pusat (Parent)](#️-a-install-netdata-di-server-pusat-parent-otomatis)
4. [🅱️ Install Manual di Server Pusat](#️-b-install-manual-di-server-pusat)
5. [Agent Deployment (170 Server Target)](#-agent-deployment-170-server-target)
6. [Netdata Cloud (Opsional)](#-netdata-cloud-opsional)
7. [Dashboard & Alert](#-dashboard--alert)
8. [Troubleshooting](#-troubleshooting)

---

## 🧱 Arsitektur

```
Server Pusat (10.0.0.5)              Server Target (170 server)
  Netdata Parent (native)            Netdata Child Agent (native)
  ├── web UI :19999                  ├── /etc/netdata/stream.conf
  ├── systemd: netdata            → parent streaming
  └── menerima stream dari 170 server └── systemd: netdata agent
                                        └── collect metrics lokal

  Akses: http://10.0.0.5:19999     → menu Nodes → lihat semua server
```

---

## ✅ Prasyarat

- **Ubuntu 24.04** (LTS)
- **Akses root/sudo** di server pusat & target
- Port **19999** terbuka di server pusat
- **API Key** dari server pusat (untuk agent)

---

## 🅰️ A. Install Netdata di Server Pusat (Parent) — Otomatis (Script)

```bash
cd netdata-monolith

# 1. Permission
chmod +x scripts/setup-netdata.sh

# 2. Pilih ikut Netdata Cloud atau tidak (boleh skip)
./scripts/setup-netdata.sh
```

Script akan:
1. Install Netdata via **kickstart.sh resmi** (https://get.netdata.cloud)
2. Buat systemd service `netdata`
3. Konfigurasi otomatis
4. (Opsional) Claim ke Netdata Cloud
5. Cek readiness di `localhost:19999`

> ⏳ Proses 2-5 menit.

### 🔐 Akses UI
```
URL: http://SERVER_PUSAS_IP:19999
Dashboard langsung — tidak ada login default (atau login via Netdata Cloud)
```

### 🔧 Firewall
```bash
sudo ufw allow 19999/tcp
```

### 🔑 Dapatkan API Key (untuk agent)
1. Buka `http://SERVER_PUSAS:19999`
2. ⚙️ Settings → **Management → API Keys**
3. Generate → permission `stream` → **Copy token**

---

## 🅱️ B. Install Manual di Server Pusat

```bash
# 1. Install dependensi
sudo apt-get update
sudo apt install -y curl wget gnupg apt-transport-https sudo

# 2. Install Netdata via kickstart
curl -SsL https://get.netdata.cloud/kickstart.sh -o /tmp/netdata-kickstart.sh
sudo sh /tmp/netdata-kickstart.sh

# 3. Restart service
sudo systemctl enable netdata
sudo systemctl status netdata

# 4. Cek
curl -s http://localhost:19999/api/v1/info | head -5
```

---

## 📦 Agent Deployment (170 Server Target)

Gunakan API key dari parent (langkah A.3).

### 🅰️ Deploy ke 1 server target (Otomatis)

```bash
cd netdata-monolith/scripts

export PARENT_URL="http://10.0.0.5:19999"
export API_KEY="token_dari_parent"

chmod +x install-agent.sh
./install-agent.sh "$PARENT_URL" "$API_KEY" 10.0.1.10
```

Script ini:
- Install Netdata native di server target (kickstart)
- Konfigurasi `stream.conf` → connect ke parent
- Restart service

### 🅱️ Install agent manual (di server target)

```bash
# 1. Install Netdata (native)
curl -SsL https://get.netdata.cloud/kickstart.sh | sudo bash

# 2. Buat / update stream.conf
sudo tee /etc/netdata/stream.conf > /dev/null << EOF
[stream]
  enabled = yes
  destination = 10.0.0.5:19999       # Ganti IP parent
  api key = TOKEN_DARI_PARENT
  timeout seconds = 60
  default port = 19999
  send as = $(hostname -I | awk '{print $1}')
EOF

# 3. Restart Netdata
sudo systemctl restart netdata

# 4. Cek log
sudo journalctl -u netdata -f
```

### 🅲 Deploy ke banyak server (bulk — 170 server)

```bash
# 1. Export API key & parent URL
export PARENT_URL="http://10.0.0.5:19999"
export API_KEY="token_dari_parent"

# 2. Siapkan daftar IP
cp servers.txt.example servers.txt
nano servers.txt       # isi 170 IP server target

# 3. Deploy ke semua server
chmod +x deploy-bulk.sh
./deploy-bulk.sh servers.txt
```

> 🔑 **Requirement**: SSH root key-based (passwordless) ke semua 170 server target.

---

## ☁️ Netdata Cloud (Opsional untuk Parent)

Saat `setup-netdata.sh`, jika memilih **"y"** saat ditanya Claim Token:

1. Buka [https://app.netdata.cloud](https://app.netdata.cloud) → login/signup
2. Create Space → Add Node → **Generate Claim Token + Claim URL**
3. Masukkan ke script setup

---

## 📊 Dashboard & Alert

Buka `http://SERVER_PUSAS:19999`:
- **Nodes** → lihat semua server target (170 node!)
- **Host** → klik untuk detail CPU, RAM, disk, network, process live

### 🔔 Alert Sederhana
Edit `/etc/netdata/health.d/custom.conf`:

```yaml
alarm: high_cpu
  lookup: average 10s of cpu.user
  units: %
  every: 1m
  warn: $value > 80
  crit: $value > 95
  to: sysadmin
```

Atau gunakan alert bawaan (cukup aktif di UI — Settings → Alert Templates).

---

## 🐞 Troubleshooting

| Masalah | Solusi |
|---------|--------|
| Agent tak konek ke parent | Pastikan port 19999 (TCP) terbuka & stream.conf benar |
| Node tak muncul di dashboard | Pastikan `api key` & `send as` (IP) di stream.conf akurat |
| `curl: (7) failed` di target | Cek jaringan — bisa beda subnet/VPC, buka firewall |
| Stream error "invalid API key" | Generate ulang key di parent → API Keys |
| Netdata high memory | Turunkan resolusi di `/etc/netdata/netdata.conf` → `update every = 5s` |

---

## 📋 Ringkasan Tahapan (Quick Reference)

```
SERVER PUSAT (10.0.0.5) — Parent:
  1. chmod +x scripts/setup-netdata.sh && ./scripts/setup-netdata.sh
  2. Buka http://10.0.0.5:19999 → dapat API key (Settings → API Keys)
  3. UFW: sudo ufw allow 19999/tcp

SERVER TARGET (170 server) — Agent:
  4. export PARENT_URL=http://10.0.0.5:19999
  5. export API_KEY=<token>
  6. ./scripts/install-agent.sh <PARENT_URL> <API_KEY> <IP_TARGET>  # single
  # ATAU
  7. ./scripts/deploy-bulk.sh servers.txt                            # bulk 170

VERIFIKASI:
  8. Buka http://10.0.0.5:19999 → Nodes → semua server muncul!
```

---

## 🔗 Referensi

- [Netdata Docs (Native)](https://learn.netdata.cloud/)
- [Streaming Guide](https://learn.netdata.cloud/docs/agent/streaming)
- [Kickstart Installer](https://learn.netdata.cloud/docs/agent/quick-start)
- [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official)

---

> ⚠️ **Catatan**: Tutorial ini bersifat edukasi. Sesuaikan konfigurasi jaringan & security policy ke environment Anda.