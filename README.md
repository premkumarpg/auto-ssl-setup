# 🔒 Auto SSL Setup Script

A single Bash script that automatically installs **Nginx**, **Certbot**, and configures a **free SSL certificate** (Let's Encrypt) for any domain — supports Static/HTML, Node.js, and Laravel/PHP apps.

Built by **Premkumar PG** — used in production to configure SSL across 15+ enterprise client servers.

---

## ⚡ What It Does

```
[1/6] ✅ Updates system packages
[2/6] ✅ Installs & starts Nginx
[3/6] ✅ Installs Certbot
[4/6] ✅ Creates Nginx config for your domain
[5/6] ✅ Configures UFW Firewall (SSH + HTTP + HTTPS)
[6/6] ✅ Installs SSL certificate (auto-redirects HTTP → HTTPS)
      ✅ Enables auto SSL renewal
```

---

## ⚙️ Requirements

- Ubuntu 20.04 / 22.04
- Root or sudo access
- Domain DNS must point to your server IP before running
- Port 80 and 443 open on your server

---

## 🚀 Quick Start

### 1. Clone the repo
```bash
git clone https://github.com/premkumarpg/auto-ssl-setup.git
cd auto-ssl-setup
```

### 2. Give execute permission
```bash
chmod +x auto-ssl-setup.sh
```

### 3. Run as root
```bash
sudo ./auto-ssl-setup.sh
```

### 4. Answer the prompts
```
Enter your domain name     : premkumarpg.com
Enter your email           : premkumarpg2231@gmail.com
Enter your app type        : 1 (Static) / 2 (Node.js) / 3 (Laravel)
```

### 5. Done! Your site is live on HTTPS ✅
```
https://premkumarpg.com
```

---

## 📦 App Types Supported

| Type | Details |
|---|---|
| 1 — Static / HTML | Simple HTML website, portfolio |
| 2 — Node.js | Reverse proxy to localhost port (default 3000) |
| 3 — Laravel / PHP | PHP-FPM + Laravel public folder setup |

---

## 🔁 SSL Auto Renewal

SSL certificates are valid for **90 days**. This script enables `certbot.timer` which automatically renews before expiry.

Test renewal manually:
```bash
certbot renew --dry-run
```

---

## 📁 Project Structure

```
auto-ssl-setup/
├── auto-ssl-setup.sh   # Main script
└── README.md           # This file
```

---

## 🛠️ Real-World Use Case

> Used this script to configure SSL across **15+ enterprise client servers** at Hivelance Technologies.
> Reduced SSL setup time from 30+ minutes manual work to under 5 minutes.
> Zero SSL expiry incidents — auto renewal handled by certbot.timer.

---

## 👨‍💻 Author

**Premkumar PG** — Linux Server Administrator & DevOps Engineer

- 📧 premkumarpg2231@gmail.com
- 📞 +91 99441 59546
- 🔗 [LinkedIn](https://linkedin.com/in/premkumar-pg)
- 🐙 [GitHub](https://github.com/premkumarpg)
- 📍 Bangalore, Karnataka

---

## 📄 License

MIT License — free to use, modify and distribute.
