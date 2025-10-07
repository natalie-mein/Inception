FROM alpine:3.21.3

# install dependencies - bash removed. not sure I need it actually
RUN apk update && apk add --no-cache \
    php83 php83-fpm php83-mysqli php83-json php83-curl php83-dom \
    php83-exif php83-fileinfo php83-mbstring php-phar \
    php83-openssl php83-xml php83-zip php83-gd php83-session \
    curl tzdata ca-certificates \
    mariadb-client \
    && rm -rf /var/cache/apk/*

# create www-data user & group
RUN addgroup -S www-data || true && adduser -S -G www-data www-data || true

# create working directory
WORKDIR /var/www/html

# install wp-cli
RUN curl -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x /usr/local/bin/wp

# copy entrypoint script
COPY tools/entrypoint.sh /usr/local/bin/wordpress-entrypoint.sh
RUN chmod +x /usr/local/bin/wordpress-entrypoint.sh

# php-fpm www config override
COPY conf/www.conf /etc/php83/php-fpm.d/www.conf

# expose PHP-FPM port
EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/wordpress-entrypoint.sh"]
CMD ["php-fpm83", "-F"]
