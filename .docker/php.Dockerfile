FROM golang:1.25.5-bookworm@sha256:09f53deea14d4019922334afe6258b7b776afc1d57952be2012f2c8c4076db05 AS go
FROM composer:2.9.2@sha256:c4f6b39889c396b86fd3603c047bb73929f05fcaa887e78f172d366e0891062b AS composer
FROM mlocati/php-extension-installer:2.9.24@sha256:b17b8107fe8480d5f88c7865b83bb121a344876272eb6b7c9e9f331c931695be AS basephpextensioninstaller

FROM go AS task
RUN go install github.com/go-task/task/v3/cmd/task@v3.46.4

FROM go AS runn
RUN go install github.com/k1LoW/runn/cmd/runn@v1.1.2

FROM go AS mysqldef
RUN go install github.com/sqldef/sqldef/cmd/mysqldef@v3.8.14

FROM go AS psqldef
RUN go install github.com/sqldef/sqldef/cmd/psqldef@v3.8.14

FROM php:8.2-cli-trixie AS phpcli82

ENV COMPOSER_HOME=/composer \
    PATH=/composer/vendor/bin:$PATH \
    COMPOSER_ALLOW_SUPERUSER=1 \
    DEBCONF_NOWARNINGS=yes

RUN apt-get update \
    && apt-get install -yq --no-install-recommends git unzip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

ARG USER_ID
ARG GROUP_ID
ARG USER_NAME
RUN groupadd -o -g ${GROUP_ID} ${USER_NAME} \
    && useradd -oml -u ${USER_ID} -g ${GROUP_ID} ${USER_NAME} \
    && install -d -o ${USER_NAME} -g ${USER_NAME} /composer /var/www/html /opt/project

RUN apt-get update && apt-get install -yq --no-install-recommends \
      dnsutils \
      iproute2 \
      iputils-ping \
      vim && \
      apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=basephpextensioninstaller /usr/bin/install-php-extensions /usr/local/bin/install-php-extensions
RUN install-php-extensions gd \
    intl \
    zip \
    bcmath \
    xdebug

COPY --from=composer /usr/bin/composer /usr/bin/composer
COPY --from=task /go/bin/task /usr/bin/task
COPY --from=runn /go/bin/runn /usr/bin/runn
USER ${USER_NAME}


FROM php:8.5-cli-trixie AS phpcli85

ENV COMPOSER_HOME=/composer \
    PATH=/composer/vendor/bin:$PATH \
    COMPOSER_ALLOW_SUPERUSER=1 \
    DEBCONF_NOWARNINGS=yes

RUN apt-get update \
    && apt-get install -yq --no-install-recommends git unzip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

ARG USER_ID
ARG GROUP_ID
ARG USER_NAME
RUN groupadd -o -g ${GROUP_ID} ${USER_NAME} \
    && useradd -oml -u ${USER_ID} -g ${GROUP_ID} ${USER_NAME} \
    && install -d -o ${USER_NAME} -g ${USER_NAME} /composer /var/www/html /opt/project

RUN apt-get update && apt-get install -yq --no-install-recommends \
      dnsutils \
      iproute2 \
      iputils-ping \
      vim && \
      apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=basephpextensioninstaller /usr/bin/install-php-extensions /usr/local/bin/install-php-extensions
RUN install-php-extensions gd \
    intl \
    zip \
    bcmath \
    xdebug

COPY --from=composer /usr/bin/composer /usr/bin/composer
COPY --from=task /go/bin/task /usr/bin/task
COPY --from=runn /go/bin/runn /usr/bin/runn
USER ${USER_NAME}