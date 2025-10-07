# second last stable version
FROM alpine:3.21.3

# install mariadb server and client
# tzdata -> mariadb uses timezones for some features
# rm -rf ... to keep image small
RUN apk update && apk add --no-cache \
    mariadb \
    mariadb-client \
    tzdata \ 
    && rm -rf /var/cache/apk/*

# create runtime directories
# chown ensures proper ownership for runtime directories
RUN mkdir -p /run/mysqld /var/lib/mysql \
    && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# copy override config (keeping vendor defaults intact)
# zzz... ensures custom config loads last so it overrides
# defaults without deleting them
COPY conf/mariadb.cnf /etc/my.cnf.d/zzz-my.cnf

RUN chmod 644 /etc/my.cnf.d/zzz-my.cnf

# copy entrypoint script
COPY tools/entrypoint.sh /usr/local/bin/mariadb-entrypoint.sh

RUN chmod +x /usr/local/bin/mariadb-entrypoint.sh

# expose mariadb port
EXPOSE 3306

# run custom entrypoint (handles init and runs mysqld in foreground)
# keeps initialization logic separate from image build
ENTRYPOINT ["/usr/local/bin/mariadb-entrypoint.sh"]
