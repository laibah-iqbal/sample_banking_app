# The Debezium Connect worker with Confluent's S3 sink connector baked in, so
# the container has every plugin it needs without a bind mount from the repo.
#
# Pinned rather than :latest, so a rebuild can't silently move Debezium or the
# Kafka version under the running connectors. 3.7.1.Final ships Kafka 4.3.1.
FROM quay.io/debezium/connect:3.7.1.Final

ARG S3_SINK_VERSION=12.1.15
# SHA-256 of that version's zip on Confluent Hub. The build fails if the
# download doesn't match, rather than installing whatever came back.
ARG S3_SINK_SHA256=7ba0ea1fbf32251b99a39f47bfcc35a0a49abdeb0a427fbf4866e14df0a32dc7

RUN set -eu; \
    zip=/tmp/kafka-connect-s3.zip; \
    curl -fsSL -o "$zip" \
      "https://hub-downloads.confluent.io/api/plugins/confluentinc/kafka-connect-s3/versions/${S3_SINK_VERSION}/confluentinc-kafka-connect-s3-${S3_SINK_VERSION}.zip"; \
    echo "${S3_SINK_SHA256}  $zip" | sha256sum -c -; \
    unzip -q "$zip" -d /tmp/s3-sink; \
    mv "/tmp/s3-sink/confluentinc-kafka-connect-s3-${S3_SINK_VERSION}" "$KAFKA_CONNECT_PLUGINS_DIR/kafka-connect-s3"; \
    rm -rf "$zip" /tmp/s3-sink

COPY minio-connector.json ./connectors/minio.json
COPY postgres-connector.json ./connectors/postgres.json
COPY register-connectors.sh ./register-connectors.sh

# Register the connectors in the background once the REST API is up, then start
# the worker through the base image's entrypoint.
CMD ["sh", "-c", "sh /register-connectors.sh & exec /docker-entrypoint.sh start"]