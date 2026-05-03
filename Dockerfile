# 1) Start from a Ruby 3.1.6 base image
FROM ruby:3.1.6

# 2) Build-time argument and environment variable (default: staging)
ARG ENVIRONMENT=staging
ENV RAILS_ENV=${ENVIRONMENT}

# 3) Set Timezone to Asia/Kolkata
ENV TZ=Asia/Kolkata

# 4) Install system dependencies
RUN apt-get update -qq \
 && apt-get install -y --no-install-recommends build-essential apt-utils libpq-dev nodejs npm redis cron tzdata \
 && ln -sf /usr/share/zoneinfo/${TZ} /etc/localtime \
 && echo ${TZ} > /etc/timezone \
 && dpkg-reconfigure -f noninteractive tzdata \
 && rm -rf /var/lib/apt/lists/*

# 5) Install Bundler
ENV BUNDLER_VERSION='2.3.26'
RUN gem install bundler --no-document -v "${BUNDLER_VERSION}"

# 6) Create a working directory
RUN mkdir /src
WORKDIR /src

# 7) Copy Gemfiles and install
COPY Gemfile Gemfile.lock ./
RUN bundle install

# 8) Copy the rest of your application
COPY . ./
RUN bundle install  # Ensure dependencies are installed

# 9) Optional environment-specific logic (production vs. staging)
RUN if [ "$ENVIRONMENT" = "production" ]; then \
      echo "Production environment detected... Running any production-specific steps here."; \
    else \
      echo "Staging (or other) environment detected... Running staging-specific steps here."; \
    fi

# 10) Adjust security settings (e.g., lowering SECLEVEL in OpenSSL config)
RUN sed -i 's/SECLEVEL=2/SECLEVEL=1/g' /etc/ssl/openssl.cnf

# 11) Precompile Rails assets *during the build* so the final image includes them
RUN rm -f tmp/pids/server.pid
# RUN bin/rake assets:clean
# RUN bin/rake assets:clobber
# RUN bin/rake assets:precompile

# 12) Expose the Rails server port (8085)
EXPOSE 8085

# ########################################################################
# # Add CRON JOBS that use curl to trigger external endpoints.
# ########################################################################
# RUN if [ "$ENVIRONMENT" = "production" ]; then \
#     echo "*/1 * * * *   curl https://api.mewamundy.com/cron_jobs/index" >> /etc/cron.d/app-cron && \
#     echo "*/5 * * * *   curl https://api.mewamundy.com/cron_jobs/sendActiveBidNotifications" >> /etc/cron.d/app-cron && \
#     echo "0 12 * * *    curl https://api.mewamundy.com/cron_jobs/per_day_run_once_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 10 * * *    curl https://api.mewamundy.com/api_v2/currencies_v2/updateConversionRate" >> /etc/cron.d/app-cron && \
#     echo "0 * * * *     curl https://api.mewamundy.com/api_v2/currencies_v2/updateConversionRateINR" >> /etc/cron.d/app-cron && \
#     echo "0 */1 * * *   curl https://api.mewamundy.com/cron_jobs/per_3hour_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "*/2 * * * *   curl https://api.mewamundy.com/cron_jobs/fetchAndnotifyProspectiveUsers" >> /etc/cron.d/app-cron && \
#     echo "*/2 * * * *   curl https://api.mewamundy.com/cron_jobs/notifyProspectivevendors" >> /etc/cron.d/app-cron && \
#     echo "*/1 * * * *   curl https://api.mewamundy.com/cron_jobs/per_min_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 */1 * * *   curl https://api.mewamundy.com/cron_jobs/per_3hour_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 */6 * * *   curl https://api.mewamundy.com/cron_jobs/refreshDashboard" >> /etc/cron.d/app-cron; \
#   else \
#     echo "*/1 * * * *   curl https://test.mewamundy.com/cron_jobs/index" >> /etc/cron.d/app-cron && \
#     echo "*/5 * * * *   curl https://test.mewamundy.com/cron_jobs/sendActiveBidNotifications" >> /etc/cron.d/app-cron && \
#     echo "0 12 * * *    curl https://test.mewamundy.com/cron_jobs/per_day_run_once_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 10 * * *    curl https://test.mewamundy.com/api_v2/currencies_v2/updateConversionRate" >> /etc/cron.d/app-cron && \
#     echo "0 * * * *     curl https://test.mewamundy.com/api_v2/currencies_v2/updateConversionRateINR" >> /etc/cron.d/app-cron && \
#     echo "0 */1 * * *   curl https://test.mewamundy.com/cron_jobs/per_3hour_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "*/2 * * * *   curl https://test.mewamundy.com/cron_jobs/fetchAndnotifyProspectiveUsers" >> /etc/cron.d/app-cron && \
#     echo "*/2 * * * *   curl https://test.mewamundy.com/cron_jobs/notifyProspectivevendors" >> /etc/cron.d/app-cron && \
#     echo "*/1 * * * *   curl https://test.mewamundy.com/cron_jobs/per_min_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 */1 * * *   curl https://test.mewamundy.com/cron_jobs/per_3hour_run_cronjob" >> /etc/cron.d/app-cron && \
#     echo "0 */6 * * *   curl https://test.mewamundy.com/cron_jobs/refreshDashboard" >> /etc/cron.d/app-cron; \
#   fi && \
#   chmod 0644 /etc/cron.d/app-cron && \
#   crontab /etc/cron.d/app-cron

########################################################################
# Start Redis, Sidekiq, and Rails server
########################################################################
COPY docker-entrypoint.sh /src/docker-entrypoint.sh
RUN chmod +x /src/docker-entrypoint.sh
CMD ["/src/docker-entrypoint.sh"]
