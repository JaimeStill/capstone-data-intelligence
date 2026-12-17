# The development stack's Mikoshi, from capstone-mikoshi's published image.
# See context/stack.md
FROM ghcr.io/jaimestill/capstone-mikoshi:0.2.0

ENV MIKOSHI_DATABASE_HOST=postgres \
    MIKOSHI_DATABASE_NAME=mikoshi \
    MIKOSHI_DATABASE_USER=mikoshi \
    MIKOSHI_DATABASE_PASSWORD=mikoshi \
    MIKOSHI_STORAGE_ENDPOINT=http://seaweedfs:8333 \
    MIKOSHI_STORAGE_ACCOUNT=admin \
    MIKOSHI_STORAGE_KEY=secret \
    MIKOSHI_NATS_URL=nats://nats:4222 \
    MIKOSHI_INGEST_NATS_QUEUE_URL=nats://nats:4222 \
    MIKOSHI_BUNREI_NATS_URL=nats://nats:4222 \
    MIKOSHI_BUNREI_BASE_URL=http://bunrei:8080/api \
    MIKOSHI_EMBEDDING_BASE_URL=https://agentgateway.lab.internal/embedding/v1 \
    MIKOSHI_EMBEDDING_MODEL=embedding \
    MIKOSHI_AGENT_BASE_URL=https://agentgateway.lab.internal/agent/v1

HEALTHCHECK --start-period=30s --start-interval=1s --interval=5s --timeout=3s --retries=5 \
    CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/8080 && printf 'GET /readyz HTTP/1.0\\r\\nHost: localhost\\r\\n\\r\\n' >&3 && head -n 1 <&3 | grep -q ' 200 '"]
