FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    php8.2 \
    php8.2-mysql \
    wget \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 80

RUN mkdir -p /usr/share/adminer && \
    wget "https://www.adminer.org/latest.php" -O /usr/share/adminer/index.php && \
    chown -R www-data:www-data /usr/share/adminer && \
    chmod 755 /usr/share/adminer

CMD ["php", "-S", "0.0.0.0:80", "-t", "/usr/share/adminer"]