# Keycloak 26.x Optimized Build
# Pre-builds configuration for faster startup (~10s vs ~30s)
#
# Full tutorial: https://www.iamdevbox.com/posts/keycloak-docker-compose-production-deployment-guide/

ARG KEYCLOAK_VERSION=26.8.3

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION} AS builder

# Build-time options live here. With `start --optimized`, setting one of these
# to a different value at runtime stops Keycloak from starting.
ARG KC_FEATURES_DISABLED=impersonation
ENV KC_FEATURES_DISABLED=${KC_FEATURES_DISABLED}
ENV KC_DB=postgres
ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=true
ENV KC_EVENT_METRICS_USER_ENABLED=true

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}

COPY --from=builder /opt/keycloak/ /opt/keycloak/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized"]
