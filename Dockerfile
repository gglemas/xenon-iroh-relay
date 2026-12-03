FROM n0computer/iroh-relay:v1.5.0

COPY relay.toml /etc/iroh-relay/relay.toml

RUN printf '%s\n' \
    '#!/bin/sh' \
    'set -eu' \
    ': > /tmp/relay.toml' \
    'if [ -n "${IROH_RELAY_ACCESS_TOKEN:-}" ] && ! grep -q "^access\.shared_token" /etc/iroh-relay/relay.toml; then' \
    '  printf "access.shared_token = [\"env-override\"]\n" >> /tmp/relay.toml' \
    'fi' \
    'tr -d "\r" < /etc/iroh-relay/relay.toml >> /tmp/relay.toml' \
    'LISTEN_PORT="${PORT:-10000}"' \
    'sed -i "s|^http_bind_addr *= *.*|http_bind_addr = \"0.0.0.0:${LISTEN_PORT}\"|" /tmp/relay.toml' \
    'exec /iroh-relay --config-path /tmp/relay.toml' \
    > /usr/local/bin/start-relay.sh \
    && chmod 0755 /usr/local/bin/start-relay.sh

USER 1000
EXPOSE 10000

ENV RUST_LOG=iroh_relay=info
ENTRYPOINT ["/usr/local/bin/start-relay.sh"]
