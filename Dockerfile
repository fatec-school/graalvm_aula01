FROM container-registry.oracle.com/graalvm/native-image:25 AS build

RUN microdnf install -y unzip findutils && microdnf clean all

WORKDIR /app

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -q dependency:go-offline

COPY src/ src/
RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -Pnative native:compile -DskipTests

FROM debian:12-slim

RUN useradd --system --uid 10001 --no-create-home app

WORKDIR /app
COPY --from=build --chown=app:app /app/target/graalvm ./graalvm

USER app
EXPOSE 8080
ENTRYPOINT ["/app/graalvm"]
