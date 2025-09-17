ARG JMETER_VERSION
FROM rbillon59/jmeter-k8s-base:${JMETER_VERSION}
USER root
## Installing java and dependencies
RUN  mkdir -p /opt/jmeter/apache-jmeter-${JMETER_VERSION}/results \
    && mkdir /opt/jmeter/apache-jmeter-${JMETER_VERSION}/logs/

## Installing active-mq dependencies
RUN wget -q -O /opt/jmeter/apache-jmeter-5.4.1/lib/activemq-all-5.4.1.jar https://repo1.maven.org/maven2/org/apache/activemq/activemq-all/5.4.1/activemq-all-5.4.1.jar

COPY ./entrypoint.sh /opt/entrypoint.sh
ENV HOME /opt/jmeter/

# Install cron
RUN apt-get update && apt-get -y install cron

# Copy the cron file to the container
COPY cron/cronfile /etc/cron.d/cronfile

# Give execution rights on the cron job
RUN chmod 0644 /etc/cron.d/cronfile

# Apply the cron job
RUN crontab /etc/cron.d/cronfile

# Start the cron daemon in the foreground
CMD ["cron", "-f"]

