#!/bin/bash
set -e

NOW=$(date +"%Y%m%d-%H%M%S")
JMETER_HOME="/opt/jmeter/apache-jmeter"
JMX_FOLDER="my-scenario"
java -version

if [ -z "${JMX_FOLDER}" ]; then
   echo "Give at least the jmx parent folder name as parameter with"
   echo "JMX_FOLDER=my-scenario docker-compose -p jmeter up -d" 
   exit 1
fi

source "/scenario/${JMX_FOLDER}/.env"

# Environment variable available :

if [ -z "${host}" ]; then
    host=google.com
fi

if [ -z "${protocol}" ]; then
    protocol=https
fi

if [ -z "${port}" ]; then
    port=443
fi

if [ -z "${XMX}" ]; then
    XMX="1g"
fi

if [ -z "${XMS}" ]; then
    XMS="1g"
fi

cp "/scenario/${JMX_FOLDER}/${JMX_FOLDER}.jmx" "${JMETER_HOME}/bin"

# Setting report and log dir
LOGS_DIR="${JMETER_HOME}/logs/${JMX_FOLDER}"
RESULTS_DIR="${JMETER_HOME}/results/${JMX_FOLDER}"
RESULTS_FILE="${RESULTS_DIR}/${NOW}-load-test-${JMX_FOLDER}-result.csv"

# Preparing JMeter vars
JMX_FILE_PATH="${JMETER_HOME}/bin/${JMX_FOLDER}.jmx"
PARAM_HOSTS_ARGS="-Jhost=${host} -Jport=${port} -Jprotocol=${protocol}"
PARAM_USERS_ARGS="-Jthreads=${threads} -Jduration=${duration} -Jrampup=${rampup} -Jjmx=${JMX_FOLDER}.jmx"
echo "server.rmi.ssl.disable=true" >> ${JMETER_HOME}/bin/jmeter.properties

# JVM args
JVM_ARGS="$JVM_ARGS -Duser.timezone=CET"
JVM_ARGS="$JVM_ARGS -Djava.net.preferIPv4Stack=true -Djava.net.preferIPv6Addresses=false"
JVM_ARGS="$JVM_ARGS -Dcom.sun.management.jmxremote.authenticate=false"
JVM_ARGS="$JVM_ARGS -Dcom.sun.management.jmxremote.ssl=false"
JVM_ARGS="$JVM_ARGS -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -Xms${XMX} -Xmx${XMS} -XX:G1ReservePercent=20 -Xss256k"
export JVM_ARGS


echo "Starting JMeter on controller"

LOG_FILE="${LOGS_DIR}/jmeter-master-${JMX_FOLDER}.jmx-${NOW}.log"
mkdir -p "${RESULTS_DIR}"


set -x

${JMETER_HOME}/bin/jmeter \
-LINFO \
-X \
-d ${JMETER_HOME} \
-n -j ${LOG_FILE} \
-l "${RESULTS_FILE}" \
${PARAM_HOSTS_ARGS} \
${PARAM_USERS_ARGS} \
-t "${JMX_FILE_PATH}" \
-e \
-o "${RESULTS_DIR}/report-${JMX_FOLDER}-${NOW}"

trap "sh ${JMETER_HOME}/bin/stoptest.sh" EXIT
