FROM mediawiki:1.43.9

RUN apt-get update && apt-get install -y --no-install-recommends \
  git \
  librsvg2-bin \
  unzip \
  imagemagick \
  libpq-dev \
  postgresql-client \
  && docker-php-ext-install -j 1 pgsql \
  && curl -fSL https://getcomposer.org/composer-stable.phar -o /usr/local/bin/composer \
  && chmod +x /usr/local/bin/composer \
  && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
  a2enmod rewrite; \
  { \
    echo '<Directory /var/www/html>'; \
    echo '  RewriteEngine On'; \
    echo '  RewriteCond %{REQUEST_FILENAME} !-f'; \
    echo '  RewriteCond %{REQUEST_FILENAME} !-d'; \
    echo '  RewriteRule ^ %{DOCUMENT_ROOT}/index.php [L]'; \
    echo '</Directory>'; \
  } > "$APACHE_CONFDIR/conf-available/short-url.conf"; \
  a2enconf short-url

COPY install-extension.sh /usr/local/bin/install-extension.sh
RUN chmod +x /usr/local/bin/install-extension.sh
COPY improliga-logo.png resources/assets/improliga-logo.png
COPY improliga-logo-small.png resources/assets/improliga-logo-small.png

RUN git clone --depth 1 --branch REL1_43 https://gerrit.wikimedia.org/r/mediawiki/extensions/Renameuser /var/www/html/extensions/Renameuser \
  && install-extension.sh https://github.com/edwardspec/mediawiki-aws-s3/archive/refs/tags/v0.13.1.tar.gz AWS

COPY LocalSettings.php /var/www/html/LocalSettings.php

