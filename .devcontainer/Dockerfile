# syntax=docker/dockerfile:1.7
ARG BASE_IMAGE=mcr.microsoft.com/devcontainers/base:bookworm
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="primeor-data-analytics-dev" \
      org.opencontainers.image.description="Entorno DevContainer con Python y SQL para Data Analytics" \
      org.opencontainers.image.version="1.1.0"

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

USER root

# Dependencias base del sistema, Python y cliente CLI de MySQL
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    python3 \
    python3-pip \
    python3-venv \
    pipx \
    default-mysql-client \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Directorios de trabajo y caché para el usuario 'vscode'
RUN mkdir -p \
      /workspaces \
      /home/vscode/.vscode-server \
      /home/vscode/.cache/pip \
 && chown -R vscode:vscode /workspaces /home/vscode

ENV PIPX_HOME="/home/vscode/.local/share/pipx" \
    PIPX_BIN_DIR="/home/vscode/.local/bin" \
    VIRTUAL_ENV="/home/vscode/.venv" \
    PATH="/home/vscode/.venv/bin:/home/vscode/.local/bin:${PATH}"

USER vscode

# Entorno virtual aislado para análisis de datos y conexión a MySQL
RUN python3 -m venv /home/vscode/.venv \
 && /home/vscode/.venv/bin/pip install --no-cache-dir --upgrade pip setuptools wheel \
 && /home/vscode/.venv/bin/pip install --no-cache-dir \
    pandas \
    numpy \
    openpyxl \
    sqlalchemy \
    pymysql \
    mysql-connector-python \
    ipykernel

WORKDIR /workspaces