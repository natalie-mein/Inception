FROM alpine:3.21.3

# install required packages
# - nginx webserver
# - gettext for envsubst (config templating)
# - openssl for ssl certificates
# - bash 
RUN apk update && apk add --no-cache \
    nginx gettext openssl && \
    mkdir -p /etc/nginx/ssl

# copy nginx configuration
COPY conf/nginx.conf /etc/nginx/http.d/default.conf

# copy entrypoint and make it executable
COPY tools/entrypoint.sh /usr/local/bin/nginx-entrypoint.sh
RUN chmod +x /usr/local/bin/nginx-entrypoint.sh

# Expose HTTPS port
EXPOSE 443

# Run entrypoint
ENTRYPOINT ["/usr/local/bin/nginx-entrypoint.sh"]
