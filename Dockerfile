# Dockerfile for Binder (https://mybinder.org)

FROM ghcr.io/sagemath/sage-binder-env:10.7

USER root

# ---------------------------
# User setup (Binder standard)
# ---------------------------
ARG NB_USER=alice
ARG NB_UID=1000

ENV NB_USER=${NB_USER}
ENV NB_UID=${NB_UID}
ENV HOME=/home/${NB_USER}

RUN id -u ${NB_USER} >/dev/null 2>&1 || \
    adduser --disabled-password --gecos "Default user" --uid ${NB_UID} ${NB_USER}

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------
# Notebook files
# ---------------------------
COPY notebooks/ ${HOME}/
RUN chown -R ${NB_USER}:${NB_USER} ${HOME}

# ---------------------------
# Register the Sage kernel
# ---------------------------
RUN mkdir -p /usr/local/share/jupyter/kernels && \
    ln -sfn /sage/venv/share/jupyter/kernels/sagemath \
            /usr/local/share/jupyter/kernels/sagemath

# ---------------------------
# Switch to user
# ---------------------------
USER ${NB_USER}
WORKDIR ${HOME}

# ---------------------------
# Python packages inside the Sage environment
# ---------------------------
RUN /sage/sage --pip install --no-cache-dir git+https://github.com/emanuel-roth/CPoly.git
