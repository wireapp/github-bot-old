FROM maven:3-openjdk-11 AS build
LABEL description="Wire Github-Bot"
LABEL project="wire-bot:github"

WORKDIR /app

# download dependencies
COPY pom.xml ./
RUN mvn verify --fail-never -U

# build
COPY src ./src
RUN mvn package -DskipTests=true

# runtime stage
FROM wirebot/runtime:1.1.1

WORKDIR /opt/github

# Copy configuration
COPY github.yaml /etc/github/

# Copy built target
COPY --from=build /app/target/github.jar /opt/github/

# create version file
ARG release_version=development
ENV RELEASE_FILE_PATH=/etc/github/release.txt
RUN echo $release_version > $RELEASE_FILE_PATH

EXPOSE  8080 8081 8082
ENTRYPOINT ["java","-javaagent:/opt/wire/lib/prometheus-agent.jar=8082:/opt/wire/lib/metrics.yaml", "-jar", "github.jar", "server", "/etc/github/github.yaml"]
