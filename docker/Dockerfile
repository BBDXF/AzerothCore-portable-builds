# Runtime image for the portable AzerothCore build produced by
# build-server.sh. The build is already self-contained (own glibc/libs, own
# MySQL, pre-initialized database, game data), so this image is just a thin
# Debian layer + that directory + an entrypoint -- no compilation here.
#
# Build context must contain the extracted build as ./acore-bin (see the
# docker-image job in .github/workflows/azerothcore.yml).
FROM debian:bookworm-slim

# procps: pgrep; sysvinit-utils (already in slim): pidof -- both used by
# start-server.sh. ca-certificates for outbound HTTPS from modules.
RUN apt-get update \
 && apt-get install -y --no-install-recommends procps ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --create-home --uid 1000 acore

COPY --chown=acore:acore acore-bin/ /opt/acore/
COPY --chown=acore:acore docker/entrypoint.sh /opt/acore/docker-entrypoint.sh

# No TTY in a container: the interactive worldserver console would hit EOF.
RUN sed -i 's|^Console.Enable = 1|Console.Enable = 0|' /opt/acore/etc/worldserver.conf \
 && chmod +x /opt/acore/docker-entrypoint.sh /opt/acore/start-server.sh

USER acore
WORKDIR /opt/acore

# Use a NAMED volume (not a bind mount) so Docker seeds it from the image's
# pre-initialized database on first run.
VOLUME ["/opt/acore/database"]

# 3724 authserver, 8085 worldserver, 7878 SOAP (if enabled in worldserver.conf)
EXPOSE 3724 8085 7878

ENTRYPOINT ["/opt/acore/docker-entrypoint.sh"]
