FROM --platform=linux/amd64 python:3.11-slim-bookworm

# Java for PySpark, plus curl and jq for REST calls from notebook cells
RUN apt-get update && apt-get install -y --no-install-recommends openjdk-17-jre-headless curl jq procps ca-certificates \
    && rm -rf /var/lib/apt/lists/*
ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

# Iceberg runtime for Spark, the same jars the partner engine uses
RUN mkdir -p /opt/jars \
    && curl -fsSL -o /opt/jars/iceberg-spark-runtime-3.5_2.12-1.11.0.jar https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.5_2.12/1.11.0/iceberg-spark-runtime-3.5_2.12-1.11.0.jar \
    && curl -fsSL -o /opt/jars/iceberg-aws-bundle-1.11.0.jar https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-aws-bundle/1.11.0/iceberg-aws-bundle-1.11.0.jar

# JupyterLab defaults for every user: no autosave
COPY overrides.json /usr/local/share/jupyter/lab/settings/overrides.json

# Spark logs errors only, so its start-up warnings don't fill notebook cells
COPY log4j2.properties /tmp/log4j2.properties
ENV SPARK_CONF_DIR=/opt/spark-conf
RUN mkdir -p /opt/spark-conf && mv /tmp/log4j2.properties /opt/spark-conf/log4j2.properties

# R kernel: sparklyr uses the same Spark install and Iceberg jars as PySpark.
ENV SPARK_HOME=/usr/local/lib/python3.11/site-packages/pyspark
RUN apt-get update && apt-get install -y --no-install-recommends r-base-core r-base-dev build-essential \
        libcurl4-openssl-dev libssl-dev libxml2-dev libzmq3-dev libuv1-dev libfontconfig1-dev \
    && rm -rf /var/lib/apt/lists/*
COPY install_r.R /tmp/install_r.R
RUN Rscript /tmp/install_r.R && rm /tmp/install_r.R

RUN useradd -m -u 1000 lab && mkdir -p /lab/notebooks && chown -R lab /lab
USER lab
WORKDIR /lab/notebooks
EXPOSE 8888

# Snowflake's endpoint sign-in protects the server, so Jupyter's own token is off
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", \
     "--IdentityProvider.token=", "--ServerApp.password=", "--ServerApp.allow_origin=*", \
     "--ServerApp.disable_check_xsrf=True", "--ServerApp.root_dir=/lab/notebooks"]
