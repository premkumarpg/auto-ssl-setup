#!/bin/bash
# ============================================================
#  Auto SSL Setup Script
#  Installs Nginx + Certbot and configures SSL for any domain
#  Author : Premkumar PG — Linux Server Administrator
#  GitHub : github.com/premkumarpg
#  Email  : premkumarpg2231@gmail.com
# ============================================================

# ── COLORS ──────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# ── BANNER ──────────────────────────────────────────────────
echo -e "${CYAN}"
echo "=============================================="
echo "   Auto SSL Setup — by Premkumar PG"
echo "   Linux Server Administrator"
echo "=============================================="
echo -e "${NC}"

# ── CHECK ROOT ──────────────────────────────────────────────
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ Please run as root: sudo ./auto-ssl-setup.sh${NC}"
    exit 1
fi

# ── GET USER INPUT ───────────────────────────────────────────
read -p "Enter your domain name (e.g. premkumarpg.com): " DOMAIN
read -p "Enter your email for SSL alerts (e.g. you@gmail.com): " EMAIL
read -p "Enter your app type [1=Static/HTML  2=Node.js  3=Laravel/PHP]: " APP_TYPE

echo ""
echo -e "${YELLOW}📋 Summary:${NC}"
echo "   Domain   : $DOMAIN"
echo "   Email    : $EMAIL"
echo "   App Type : $APP_TYPE"
echo ""
read -p "Proceed? (y/n): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Aborted."
    exit 0
fi

# ── STEP 1: UPDATE SYSTEM ────────────────────────────────────
echo ""
echo -e "${CYAN}[1/6] Updating system packages...${NC}"
apt update -y && apt upgrade -y
echo -e "${GREEN}✅ System updated${NC}"

# ── STEP 2: INSTALL NGINX ────────────────────────────────────
echo ""
echo -e "${CYAN}[2/6] Installing Nginx...${NC}"
apt install nginx -y
systemctl start nginx
systemctl enable nginx
echo -e "${GREEN}✅ Nginx installed and started${NC}"

# ── STEP 3: INSTALL CERTBOT ─────────────────────────────────
echo ""
echo -e "${CYAN}[3/6] Installing Certbot...${NC}"
apt install certbot python3-certbot-nginx -y
echo -e "${GREEN}✅ Certbot installed${NC}"

# ── STEP 4: CREATE NGINX CONFIG ─────────────────────────────
echo ""
echo -e "${CYAN}[4/6] Creating Nginx config for $DOMAIN...${NC}"

WEBROOT="/var/www/$DOMAIN"
mkdir -p "$WEBROOT"

if [ "$APP_TYPE" == "1" ]; then
    # Static / HTML site
    cat > /etc/nginx/sites-available/$DOMAIN << NGINX
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;

    root $WEBROOT;
    index index.html index.htm;

    location / {
        try_files \$uri \$uri/ =404;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-XSS-Protection "1; mode=block";
    add_header X-Content-Type-Options "nosniff";
}
NGINX

elif [ "$APP_TYPE" == "2" ]; then
    # Node.js reverse proxy (default port 3000)
    read -p "Enter your Node.js app port (default 3000): " NODE_PORT
    NODE_PORT=${NODE_PORT:-3000}
    cat > /etc/nginx/sites-available/$DOMAIN << NGINX
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;

    location / {
        proxy_pass http://localhost:$NODE_PORT;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-XSS-Protection "1; mode=block";
    add_header X-Content-Type-Options "nosniff";
}
NGINX

elif [ "$APP_TYPE" == "3" ]; then
    # Laravel / PHP
    apt install php-fpm php-mysql php-mbstring php-xml php-bcmath -y
    PHP_VERSION=$(php -r "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION;")
    cat > /etc/nginx/sites-available/$DOMAIN << NGINX
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;

    root $WEBROOT/public;
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$realpath_root\$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.ht {
        deny all;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-XSS-Protection "1; mode=block";
    add_header X-Content-Type-Options "nosniff";
}
NGINX
fi

# Enable site
ln -sf /etc/nginx/sites-available/$DOMAIN /etc/nginx/sites-enabled/$DOMAIN
rm -f /etc/nginx/sites-enabled/default

# Test Nginx config
nginx -t
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Nginx config error! Check above output.${NC}"
    exit 1
fi

systemctl reload nginx
echo -e "${GREEN}✅ Nginx config created and reloaded${NC}"

# ── STEP 5: SETUP UFW FIREWALL ───────────────────────────────
echo ""
echo -e "${CYAN}[5/6] Configuring UFW Firewall...${NC}"
apt install ufw -y
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable
echo -e "${GREEN}✅ Firewall configured (SSH + HTTP + HTTPS allowed)${NC}"

# ── STEP 6: INSTALL SSL CERTIFICATE ─────────────────────────
echo ""
echo -e "${CYAN}[6/6] Installing SSL Certificate for $DOMAIN...${NC}"
certbot --nginx -d "$DOMAIN" -d "www.$DOMAIN" --non-interactive --agree-tos -m "$EMAIL" --redirect
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ SSL Certificate installed successfully!${NC}"
else
    echo -e "${RED}❌ SSL failed. Make sure your domain DNS is pointing to this server IP.${NC}"
    echo -e "${YELLOW}   Try manually: certbot --nginx -d $DOMAIN -d www.$DOMAIN${NC}"
fi

# ── AUTO RENEWAL CHECK ───────────────────────────────────────
systemctl enable certbot.timer
echo -e "${GREEN}✅ Auto SSL renewal enabled (runs every 12 hours)${NC}"

# ── DONE ─────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}=============================================="
echo "  ✅ SETUP COMPLETE!"
echo "=============================================="
echo -e "${NC}"
echo "  Domain    : https://$DOMAIN"
echo "  Webroot   : $WEBROOT"
echo "  Nginx cfg : /etc/nginx/sites-available/$DOMAIN"
echo "  SSL cert  : /etc/letsencrypt/live/$DOMAIN/"
echo "  SSL renew : auto (certbot.timer)"
echo ""
echo -e "${YELLOW}📌 Next Steps:"
echo "  1. Upload your website files to: $WEBROOT"
echo "  2. Test SSL: https://www.ssllabs.com/ssltest/"
echo "  3. Test renewal: certbot renew --dry-run"
echo -e "${NC}"
