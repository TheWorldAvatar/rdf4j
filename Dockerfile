ARG RDF_VERSION=6.1.0
FROM eclipse/rdf4j-workbench:${RDF_VERSION}-tomcat AS base
FROM ubuntu:22.04 AS updater
ARG RDF_VERSION
COPY --from=base /usr/local/tomcat/webapps/rdf4j-server.war /rdf4j-server.war
COPY tools/federation/target/rdf4j-tools-federation-${RDF_VERSION}.jar /WEB-INF/lib/
RUN apt update && apt install -y zip && zip -r -u /rdf4j-server.war /WEB-INF

# Final workbench
FROM tomcat:11.0-jdk25-temurin-noble

RUN apt-get clean && apt-get update && apt-get upgrade -y && apt-get install curl -y && apt-get clean

ENV JAVA_OPTS="-Xmx2g"
ENV CATALINA_OPTS="-Dorg.eclipse.rdf4j.appdata.basedir=/var/rdf4j -Dorg.eclipse.rdf4j.rio.jsonld_secure_mode=false -Drdf4j.query.breaker.enabled=true"

RUN	rm -rf /usr/local/tomcat/webapps/* && \
	mkdir -p /var/rdf4j && \
	chown -R 65532 /var/rdf4j /usr/local/tomcat && \
	chmod a+x /usr/local/tomcat /usr/local/tomcat/bin /usr/local/tomcat/bin/catalina.sh

COPY --from=updater /rdf4j-server.war /usr/local/tomcat/webapps/rdf4j-server.war

COPY --from=base /usr/local/tomcat/conf/web.xml /usr/local/tomcat/conf/web.xml

WORKDIR /usr/local/tomcat/

EXPOSE 8080



