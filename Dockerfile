FROM ruby:3.2.2

ENV RAILS_ENV=development \
    BUNDLE_WITHOUT=""

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    default-mysql-client \
    libjemalloc2 \
    libvips \
    build-essential \
    default-libmysqlclient-dev \
    git \
    libyaml-dev \
    pkg-config \
    nodejs && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /rails

RUN gem install bundler

COPY Gemfile Gemfile.lock ./
RUN if [ "$RAILS_ENV" = "production" ]; then \
      bundle install --without development test; \
    else \
      bundle install; \
    fi

COPY . .

# Assets only for production (Heroku)
RUN if [ "$RAILS_ENV" = "production" ]; then \
      SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile; \
    fi

EXPOSE 3000

ENTRYPOINT ["./entrypoint.sh"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
