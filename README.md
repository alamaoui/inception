# 🐳 Inception - System Administration with Docker

A complete infrastructure setup using Docker Compose with NGINX, WordPress, and MariaDB, following 42 School's Inception project requirements.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Services](#services)
- [Technical Details](#technical-details)
- [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

This project sets up a complete web infrastructure using Docker containers:
- **NGINX** web server with TLS/SSL
- **WordPress** with PHP-FPM
- **MariaDB** database
- **Adminer** database management tool (bonus)
- **Portfolio** static website (bonus)

All services run in separate Docker containers, orchestrated with Docker Compose.

---

## 🏗️ Architecture

```
                     ┌─────────────────┐
                     │   Internet      │
                     └────────┬────────┘
                              │
                     ┌────────▼────────┐
                     │  NGINX:443      │ ◄── TLS/SSL
                     │  (Reverse Proxy)│
                     └────────┬────────┘
                              │
                     ┌────────▼────────┐
                     │ WordPress:9000  │ ◄── PHP-FPM
                     │  (Application)  │
                     └────────┬────────┘
                              │
                     ┌────────▼────────┐
                     │  MariaDB:3306   │ ◄── Database
                     │    (Database)   │
                     └─────────────────┘

         Bonus Services:
         ┌──────────────┐  ┌──────────────┐
         │ Adminer:8080 │  │Portfolio:8081│
         └──────────────┘  └──────────────┘
```

---

## 📦 Prerequisites

- **Docker Engine** 20.10 or higher
- **Docker Compose** v2 or higher
- **sudo/root access** (for /etc/hosts and port 443)
- **4GB RAM** minimum
- **10GB disk space** minimum

---

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone <repo-url>
cd inception
```

### 2. Configure Domain Name

Add your domain to `/etc/hosts`:

```bash
sudo sh -c 'echo "127.0.0.1 yourlogin.42.fr" >> /etc/hosts'
```

**Replace `yourlogin` with your actual 42 login!**

### 3. Create Environment Variables File

**Important:** You must create a `.env` file with your own credentials!

**Option 1 - Using the template:**
```bash
cd srcs
cp .env.example .env
nano .env
# Edit all values: replace 'yourlogin' and all passwords
```

**Option 2 - Creating from scratch:**
```bash
cd srcs
nano .env
```

Add the following content (replace ALL values with your own):

```bash
# Domain Configuration
DOMAIN_NAME=yourlogin.42.fr

# MySQL/MariaDB Configuration
MYSQL_ROOT_PASSWORD=your_secure_root_password
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=your_secure_db_password

# WordPress Configuration
WP_TITLE=Inception
WP_ADMIN_USER=yourlogin
WP_ADMIN_PASSWORD=your_secure_admin_password
WP_ADMIN_EMAIL=yourlogin@student.42.fr
WP_USER=regularuser
WP_USER_PASSWORD=your_secure_user_password
WP_USER_EMAIL=user@student.42.fr
WP_URL=https://yourlogin.42.fr
```

**Security Notes:**
- ⚠️ The `.env` file is NOT included in the repository
- ⚠️ A `.env.example` template is provided for reference
- ⚠️ Never commit passwords to git!
- ⚠️ Use strong, unique passwords
- ⚠️ Admin username must NOT contain "admin" (use your login instead)

### 4. Build and Launch

```bash
make
```

This will:
- ✅ Build all Docker images from scratch
- ✅ Create Docker network (`inception`)
- ✅ Create and mount volumes
- ✅ Start all containers in the correct order
- ✅ Initialize MariaDB database
- ✅ Install and configure WordPress

**First startup takes 2-3 minutes.**

---

## 🎮 Usage

### Available Commands

| Command | Description |
|---------|-------------|
| `make` or `make up` | Build and start all containers |
| `make down` | Stop and remove containers |
| `make stop` | Stop containers without removing |
| `make start` | Start stopped containers |
| `make restart` | Restart all containers |
| `make clean` | Stop containers and remove volumes |
| `make fclean` | Full cleanup (removes all data!) |
| `make re` | Clean rebuild (fclean + up) |
| `make logs` | View real-time logs |
| `make ps` | Show container status |

### Access URLs

| Service | URL | Purpose |
|---------|-----|---------|
| **WordPress** | https://yourlogin.42.fr | Main website |
| **WordPress Admin** | https://yourlogin.42.fr/wp-admin/ | Admin dashboard |
| **Adminer** | http://localhost:8080 | Database management |
| **Portfolio** | http://localhost:8081 | Static website |

**Note:** Replace `yourlogin` with your actual 42 login in all URLs.

---

## 🔐 Credentials

All credentials are defined in your `srcs/.env` file that you created during installation.

### WordPress Admin
- **Username:** Value of `WP_ADMIN_USER` in .env
- **Password:** Value of `WP_ADMIN_PASSWORD` in .env
- **Email:** Value of `WP_ADMIN_EMAIL` in .env

### WordPress Regular User
- **Username:** Value of `WP_USER` in .env
- **Password:** Value of `WP_USER_PASSWORD` in .env
- **Email:** Value of `WP_USER_EMAIL` in .env

### Adminer (Database Access)
- **System:** `MySQL`
- **Server:** `mariadb`
- **Username:** Value of `MYSQL_USER` in .env
- **Password:** Value of `MYSQL_PASSWORD` in .env
- **Database:** Value of `MYSQL_DATABASE` in .env

### MariaDB Root Access
- **Username:** `root`
- **Password:** Value of `MYSQL_ROOT_PASSWORD` in .env
- **Access:** Only from within mariadb container

⚠️ **Security Reminder:** Keep your `.env` file secure and never commit it to git!

### MariaDB Root
- **Password:** `XXXXXX`
- **Access:** Only from within mariadb container

⚠️ **Change these passwords in `srcs/.env` before production use!**

---

## 🛠️ Services

---

## 🛠️ Services

### 1. NGINX (Web Server)
- **Base Image:** Debian Bookworm
- **Port:** 443 (HTTPS only)
- **Features:**
  - TLS 1.2/1.3 encryption
  - Self-signed SSL certificate
  - Reverse proxy to WordPress
  - Blocks HTTP (port 80)
- **Configuration:** `srcs/requirements/nginx/conf/nginx.conf`

### 2. WordPress (Application)
- **Base Image:** Debian Bookworm
- **Port:** 9000 (PHP-FPM, internal)
- **Features:**
  - PHP 8.2 with FPM
  - WP-CLI for automated installation
  - Two users (admin + author)
  - Automatic database connection
- **Volume:** `/home/$USER/data/wordpress`
- **Setup Script:** `srcs/requirements/wordpress/tools/setup-wordpress.sh`

### 3. MariaDB (Database)
- **Base Image:** Debian Bookworm
- **Port:** 3306 (internal only)
- **Features:**
  - Persistent data storage
  - Automatic initialization
  - User access control
  - Health checks
- **Volume:** `/home/$USER/data/mariadb`
- **Init Script:** `srcs/requirements/mariadb/tools/init-db.sh`

### 4. Adminer (Bonus - Database Management)
- **Base Image:** Debian Bookworm
- **Port:** 8080 (HTTP)
- **Features:**
  - Web-based database interface
  - Lightweight (single PHP file)
  - Alternative to phpMyAdmin

### 5. Portfolio (Bonus - Static Site)
- **Base Image:** Debian Bookworm
- **Port:** 8081 (HTTP)
- **Features:**
  - Static HTML website
  - Served by NGINX

---

## 🔧 Technical Details

### Directory Structure

```
inception/
├── Makefile                          # Project automation
├── README.md                         # This file
├── .gitignore                        # Git ignore rules
└── srcs/
    ├── .env                          # Environment variables (not in git)
    ├── docker-compose.yml            # Service orchestration
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile            # MariaDB image
        │   ├── conf/
        │   │   └── 50-server.cnf     # MariaDB configuration
        │   └── tools/
        │       └── init-db.sh        # Database initialization
        ├── wordpress/
        │   ├── Dockerfile            # WordPress image
        │   └── tools/
        │       └── setup-wordpress.sh # WordPress setup
        ├── nginx/
        │   ├── Dockerfile            # NGINX image
        │   └── conf/
        │       └── nginx.conf        # NGINX configuration
        └── bonus/
            ├── adminer/
            │   └── Dockerfile        # Adminer image
            └── portfolio/
                ├── Dockerfile        # Portfolio image
                └── conf/
                    └── index.html    # Static website
```

### Docker Network

- **Name:** `inception`
- **Type:** `bridge`
- **Purpose:** Internal communication between containers
- **DNS:** Automatic service name resolution

### Volumes (Persistent Storage)

| Volume | Container Path | Host Path | Purpose |
|--------|---------------|-----------|---------|
| `mariadb` | `/var/lib/mysql` | `/home/$USER/data/mariadb` | Database files |
| `wordpress` | `/var/www/html` | `/home/$USER/data/wordpress` | WordPress files |

### Container Communication

```
NGINX (443) → WordPress (9000) → MariaDB (3306)
     ↓
  Browser
```

- NGINX forwards PHP requests to WordPress via FastCGI
- WordPress connects to MariaDB via MySQL protocol
- All communication over internal Docker network
- Only NGINX port 443 exposed to host

### Security Features

✅ **TLS/SSL:** Only TLS 1.2 and 1.3 (older versions disabled)  
✅ **Strong Ciphers:** HIGH encryption algorithms  
✅ **No Hardcoded Secrets:** All passwords in .env file  
✅ **Limited Access:** WordPress user can't access system database  
✅ **No Admin Username:** Admin is your login, not `admin`  
✅ **Port Security:** HTTP (80) blocked, only HTTPS (443)  

### Health Checks

**MariaDB:**
```yaml
test: mysqladmin ping -h localhost -u root -p$MYSQL_ROOT_PASSWORD
```

**WordPress:**
```yaml
test: pidof php-fpm8.2
```

Ensures services are fully ready before dependent services start.

---

## 🐛 Troubleshooting

### Issue: "Port 443 is already in use"

**Solution 1:** Stop conflicting service
```bash
sudo systemctl stop apache2
sudo systemctl stop nginx
```

**Solution 2:** Use alternative port (development only)
```yaml
# In docker-compose.yml, change:
ports:
  - "8443:443"  # Use port 8443 instead
```

### Issue: "Permission denied on /home/$USER/data"

**Solution:**
```bash
sudo chown -R $USER:$USER /home/$USER/data
sudo chmod -R 755 /home/$USER/data
```

### Issue: "MariaDB container keeps restarting"

**Check logs:**
```bash
docker logs mariadb
```

**Common fix:**
```bash
make fclean  # Remove corrupted data
make         # Fresh start
```

### Issue: "WordPress shows database connection error"

**Causes:**
- MariaDB not fully initialized yet (wait 30 seconds)
- Wrong credentials in .env file
- Network issue

**Solution:**
```bash
# Check MariaDB is healthy
docker ps

# Check logs
docker logs wordpress
docker logs mariadb

# Test database connection
docker exec mariadb mysql -u wpuser -p<YOUR_PASSWORD> wordpress -e "SHOW TABLES;"
```

### Issue: "Can't access https://yourlogin.42.fr"

**Check /etc/hosts:**
```bash
cat /etc/hosts | grep yourlogin
```

Should show: `127.0.0.1 yourlogin.42.fr`

**Test DNS:**
```bash
ping yourlogin.42.fr
# Should ping 127.0.0.1
```

### Issue: "Browser shows SSL warning"

**This is normal!** 
- We use self-signed certificate (not from Certificate Authority)
- Click "Advanced" → "Proceed to site"
- For production, use Let's Encrypt certificate

### Issue: "Changes to configuration not reflected"

**Rebuild containers:**
```bash
make re  # Clean rebuild
```

---

## 📚 Useful Commands

### Docker Inspection

```bash
# View all containers
docker ps

# View all images
docker images

# View networks
docker network ls
docker network inspect inception

# View volumes
docker volume ls
docker volume inspect srcs_mariadb
docker volume inspect srcs_wordpress

# View logs
docker logs mariadb
docker logs wordpress
docker logs nginx

# Execute commands in container
docker exec -it mariadb bash
docker exec -it wordpress bash
docker exec nginx nginx -t  # Test nginx config
```

### Database Operations

```bash
# Access MariaDB as root
docker exec -it mariadb mysql -u root -prootps123

# Access as WordPress user
docker exec -it mariadb mysql -u wpuser -pwpps123 wordpress

# Show databases
docker exec mariadb mysql -u wpuser -pwpps123 -e "SHOW DATABASES;"

# Show WordPress tables
docker exec mariadb mysql -u wpuser -pwpps123 wordpress -e "SHOW TABLES;"

# Show WordPress users
docker exec mariadb mysql -u wpuser -pwpps123 wordpress \
  -e "SELECT user_login, user_email FROM wp_users;"
```

### WordPress Operations

```bash
# Access WP-CLI
docker exec wordpress wp --info --allow-root

# List WordPress users
docker exec wordpress wp user list --allow-root

# Update WordPress
docker exec wordpress wp core update --allow-root

# Install plugin
docker exec wordpress wp plugin install <plugin-name> --activate --allow-root
```

---

## ✅ Project Requirements Compliance

| Requirement | Status |
|-------------|--------|
| Custom Dockerfiles (no DockerHub images) | ✅ |
| Debian Bookworm base images | ✅ |
| NGINX with TLS only | ✅ |
| WordPress + PHP-FPM (no NGINX) | ✅ |
| MariaDB (no NGINX) | ✅ |
| Volumes for persistence | ✅ |
| Docker network (no host mode) | ✅ |
| No --link or links: | ✅ |
| No infinite loops or tail -f | ✅ |
| Proper ENTRYPOINT (no background processes) | ✅ |
| Automatic restart on crash | ✅ |
| Admin username doesn't contain "admin" | ✅ |
| Environment variables in .env | ✅ |
| .env not in git | ✅ |
| TLS 1.2/1.3 only | ✅ |
| Domain name configuration | ✅ |

---

## 📖 Additional Resources

### Docker Documentation
- [Docker Compose](https://docs.docker.com/compose/)
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Docker Networks](https://docs.docker.com/network/)

### Service Documentation
- [NGINX Documentation](https://nginx.org/en/docs/)
- [WordPress Documentation](https://wordpress.org/support/)
- [MariaDB Documentation](https://mariadb.org/documentation/)

---

## 👤 Author

**Project:** Inception  
**Author:** alamaoui  
**School:** 1337  

---

## 📝 License

This project is part of 42 School curriculum.

---

## 🎓 Learning Objectives

This project teaches:
- ✅ Docker containerization
- ✅ Docker Compose orchestration
- ✅ System administration
- ✅ Network configuration
- ✅ Security best practices
- ✅ Web server configuration
- ✅ Database management
- ✅ Service dependencies
- ✅ Volume management
- ✅ SSL/TLS encryption

---

**Made with ❤️ at 1337**