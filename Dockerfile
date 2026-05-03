FROM kong:3.6

USER root
RUN apt-get update && apt-get install -y gettext-base

COPY plugins/jwt-claims-headers /usr/local/share/lua/5.1/kong/plugins/jwt-claims-headers
COPY plugins/cancel-order-orchestrator /usr/local/share/lua/5.1/kong/plugins/cancel-order-orchestrator

COPY kong.yaml.template /kong/declarative/kong.yaml.template
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV KONG_DATABASE=off
ENV KONG_DECLARATIVE_CONFIG=/kong/declarative/kong.yaml
ENV KONG_PROXY_ACCESS_LOG=/dev/stdout
ENV KONG_ADMIN_ACCESS_LOG=/dev/stdout
ENV KONG_PROXY_ERROR_LOG=/dev/stderr
ENV KONG_ADMIN_ERROR_LOG=/dev/stderr
ENV KONG_PROXY_LISTEN="0.0.0.0:8000"
ENV KONG_ADMIN_LISTEN="0.0.0.0:8001"
ENV KONG_PLUGINS=bundled,jwt-claims-headers,cancel-order-orchestrator

EXPOSE 8000 8001

ENTRYPOINT ["/entrypoint.sh"]
