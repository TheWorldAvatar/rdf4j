ARG RDF_VERSION
FROM eclipse/rdf4j-workbench:${RDF_VERSION}-tomcat AS base
FROM ubuntu:22.04 AS updater
ARG RDF_VERSION
COPY --from=base /usr/local/tomcat/webapps/rdf4j-server.war /rdf4j-server.war
COPY core/http/client/target/rdf4j-http-client-${RDF_VERSION}.jar /WEB-INF/lib/
RUN apt update && apt install -y zip && zip -r -u /rdf4j-server.war /WEB-INF

FROM base

COPY --from=updater /rdf4j-server.war /usr/local/tomcat/webapps/rdf4j-server.war