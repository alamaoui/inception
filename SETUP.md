# Quick Setup Guide

## Before You Start

This project requires you to create your own `.env` file with credentials.

## Step-by-Step Setup

1. **Copy the template:**
   ```bash
   cp srcs/.env.example srcs/.env
   ```

2. **Edit the .env file:**
   ```bash
   nano srcs/.env
   ```

3. **Replace these values:**
   - `yourlogin` → Your actual 42 login
   - `your_secure_root_password` → Strong root password
   - `your_secure_db_password` → Strong database password
   - `your_secure_admin_password` → Strong admin password
   - `your_secure_user_password` → Strong user password

4. **Update /etc/hosts:**
   ```bash
   sudo sh -c 'echo "127.0.0.1 yourlogin.42.fr" >> /etc/hosts'
   ```
   (Replace `yourlogin` with your actual login)

5. **Create data directories:**
   ```bash
   sudo mkdir -p /home/$USER/data/mariadb /home/$USER/data/wordpress
   sudo chown -R $USER:$USER /home/$USER/data
   ```

6. **Launch:**
   ```bash
   make
   ```

7. **Access:**
   - Website: https://yourlogin.42.fr
   - Admin: https://yourlogin.42.fr/wp-admin/

## Security Reminders

- ✅ `.env` file is in `.gitignore` (never committed)
- ✅ Use strong, unique passwords
- ✅ Admin username must NOT contain "admin"
- ✅ Keep your `.env` file secure

## Need Help?

Read the full [README.md](README.md) for detailed information.
