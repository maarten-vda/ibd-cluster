FROM eclipse-temurin:17-jdk AS build
WORKDIR /build
COPY src/ src/
RUN javac -cp src -d classes src/ibdcluster/ClustMain.java \
    && jar --create --file ibd-cluster.jar --main-class ibdcluster.ClustMain -C classes .

FROM eclipse-temurin:17-jre
COPY --from=build /build/ibd-cluster.jar /opt/ibd-cluster.jar
COPY LICENSE-2.0.txt /opt/
WORKDIR /data
RUN printf '%s\n' '#!/bin/sh' \
    'case "$1" in -h|--help) set -- help ;; esac' \
    'exec java -jar /opt/ibd-cluster.jar "$@"' > /usr/local/bin/ibd-cluster \
    && chmod 755 /usr/local/bin/ibd-cluster \
    && ibd-cluster --help
ENTRYPOINT ["ibd-cluster"]
