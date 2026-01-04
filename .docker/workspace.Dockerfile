FROM golang:1.25.5-bookworm@sha256:09f53deea14d4019922334afe6258b7b776afc1d57952be2012f2c8c4076db05 AS go

FROM go AS task
RUN go install github.com/go-task/task/v3/cmd/task@v3.46.4

FROM go AS runn
RUN go install github.com/k1LoW/runn/cmd/runn@v1.1.2


FROM ubuntu:24.04 AS ubuntu2404
RUN apt-get update && \
    apt-get install -yq \
      curl \
      git \
      unzip \
      dnsutils \
      iproute2 \
      iputils-ping \
      vim \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=task /go/bin/task /usr/bin/task
COPY --from=runn /go/bin/runn /usr/bin/runn

ARG USER_ID
ARG GROUP_ID
ARG USER_NAME
RUN groupadd -o -g ${GROUP_ID} ${USER_NAME} \
    && useradd -oml -u ${USER_ID} -g ${GROUP_ID} ${USER_NAME} \
    && install -d -o ${USER_NAME} -g ${USER_NAME} /var/www/html /opt/workspace

USER ${USER_NAME}

WORKDIR /opt/workspace