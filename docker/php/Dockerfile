FROM php:8.2-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
    unzip \
    curl \
    ca-certificates \
    && (apt-get install -y --no-install-recommends libaio1t64 || apt-get install -y --no-install-recommends libaio1) \
    && rm -rf /var/lib/apt/lists/*

# Ensure libaio.so.1 exists even on newer Debian (libaio1t64 provides libaio.so.1t64)
RUN if [ ! -e /usr/lib/x86_64-linux-gnu/libaio.so.1 ] && [ -e /usr/lib/x86_64-linux-gnu/libaio.so.1t64 ]; then \
      ln -s /usr/lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/x86_64-linux-gnu/libaio.so.1; \
    fi

# Install Oracle Instant Client 21.15 (Basic Lite + SDK)
WORKDIR /opt/oracle
RUN curl -fsSL -o basiclite.zip "https://download.oracle.com/otn_software/linux/instantclient/2115000/instantclient-basiclite-linux.x64-21.15.0.0.0dbru.zip" \
    && curl -fsSL -o sdk.zip "https://download.oracle.com/otn_software/linux/instantclient/2115000/instantclient-sdk-linux.x64-21.15.0.0.0dbru.zip" \
    && unzip -q basiclite.zip \
    && unzip -q sdk.zip \
    && rm -f basiclite.zip sdk.zip \
    && ln -s /opt/oracle/instantclient_21_15 /opt/oracle/instantclient \
    && echo "/opt/oracle/instantclient" > /etc/ld.so.conf.d/oracle-instantclient.conf \
    && ldconfig

# Build and enable PHP OCI8 extension
RUN echo "instantclient,/opt/oracle/instantclient" | pecl install oci8-3.3.0 \
    && docker-php-ext-enable oci8 \
    && a2enmod rewrite

ENV NLS_LANG=AMERICAN_AMERICA.AL32UTF8

# Configure Apache DocumentRoot to /var/www/html/public
RUN sed -ri -e 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!/var/www/html/public!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

WORKDIR /var/www/html
