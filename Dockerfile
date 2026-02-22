# Keycloak 26.x Optimized Build
# Pre-builds configuration for faster startup (~10s vs ~30s)
#
# Full tutorial: https://www.iamdevbox.com/posts/keycloak-docker-compose-production-deployment-guide/

FROM quay.io/keycloak/keycloak:26.1 AS builder

ENV KC_DB=postgres
ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=true
ENV KC_CACHE=ispn

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:26.1

COPY --from=builder /opt/keycloak/ /opt/keycloak/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized"]
