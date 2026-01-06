# Docker Containerization

This directory contains the `Dockerfile` for the Java application.

## Design Choices

1.  **Multi-Stage Build**:
    *   **Stage 1 (Build)**: Uses the `maven:3.9-amazoncorretto-17` image.
    *   **Stage 2 (Runtime)**: Uses the `amazoncorretto:17-alpine` image.

2.  **Layer Caching**:
    *   We use `mvn dependency:go-offline` to download dependencies *before* copying the full source code.
    *   This creates a cached layer for dependencies. If you only change your Java code (and not `pom.xml`), Docker will reuse the dependency layer, significantly speeding up builds.

3.  **Base Image**:
    *   **Amazon Corretto 17** is used for both build and runtime environments as requested.

4.  **Security**:
    *   **Non-Root User**: Runs as `appuser`.

5.  **Health Check**:
    *   Native `HEALTHCHECK` using `wget`.
    *   **Note**: `wget` is pre-installed on Alpine (BusyBox). Using `curl` would require installing an extra package.

## Usage

To build the image (from the repository root):

```bash
docker build -f docker/Dockerfile -t java-app .
```

To run the container:

```bash
docker run -p 8080:8080 java-app
```
