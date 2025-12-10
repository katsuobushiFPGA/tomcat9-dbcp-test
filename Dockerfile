FROM tomcat:9.0-jdk11-openjdk
RUN curl -L -o lib/postgresql-42.7.2.jar https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.2/postgresql-42.7.2.jar
