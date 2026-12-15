# Dockerfile
FROM debian:bookworm AS builder

ARG BRANCH=unstable
ARG BUILD_TYPE=build-ninja-debugoptimized
ARG DEBIAN_FRONTEND=noninteractive
# --- Add ARG for commit SHA ---
ARG COMMIT_SHA=unknown
# --- Add ARG for INCLUDE_DPP ---
ARG INCLUDE_DPP=OFF
# -----------------------------

# Install necessary build dependencies
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
    build-essential \
    default-libmysqlclient-dev \
    liblua5.3-dev \
    libdb5.3-dev \
    libssl-dev \
    cmake \
    git \
    default-jre \
    libboost-all-dev \
    lld \
    libjemalloc-dev \
    ninja-build \
    gdb \
    wget \
    ca-certificates \
    gnupg \
    curl \
    lsb-release \
    software-properties-common \
    tmux \
    libhiredis-dev \
    && rm -rf /var/lib/apt/lists/*

ARG INCLUDE_DPP=OFF


# Install DPP (Discord++ library)
RUN git clone --depth=1 https://github.com/brainboxdotcc/DPP.git /opt/dpp \
 && cd /opt/dpp \
 && cmake . \
 && make -j$(nproc) \
 && make install \
 && cp /usr/local/lib/libdpp.so* /usr/lib/ \
 && ldconfig \
 && rm -rf /opt/dpp

 

# Install LLVM 19 (clang19)
RUN wget -O /tmp/llvm.sh https://apt.llvm.org/llvm.sh && \
    chmod +x /tmp/llvm.sh && \
    /tmp/llvm.sh 19 && \
    rm /tmp/llvm.sh

# Set up SSH for git clone
RUN mkdir -p /root/.ssh

# Build settings
ARG USE_SSH_KEY=false
ARG USE_LOCAL_REPO=false

# Set repository URLs
ARG REPO_URL_HTTPS=https://github.com/swgsremu/srswgemu2.git
ARG REPO_URL_SSH=git@github.com:swgsremu/srswgemu2.git

# Install SSH client for SSH operations
RUN apt-get install -y --no-install-recommends openssh-client

# SSH key handling for GitHub access
ARG ACCEPT_GITHUB_HOST_KEY=true

# Create SSH directory and setup key
# This step primarily sets up SSH keys IF USE_SSH_KEY=true
RUN --mount=type=secret,id=deploy_key,target=/root/deploy_key \
    if [ "$USE_SSH_KEY" = "true" ] && [ -f "/root/deploy_key" ]; then \
      echo "Setting up SSH access with deploy key"; \
      # Create SSH directory and set permissions
      mkdir -p /root/.ssh && chmod 700 /root/.ssh; \
      # Copy the key and set proper permissions
      cp /root/deploy_key /root/.ssh/id_ed25519; \
      chmod 600 /root/.ssh/id_ed25519; \
      # Add GitHub's host key to known_hosts
      if [ "$ACCEPT_GITHUB_HOST_KEY" = "true" ]; then \
        # Accept GitHub's host key automatically
        echo "github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=" >> /root/.ssh/known_hosts; \
        echo "github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=" >> /root/.ssh/known_hosts; \
        echo "github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl" >> /root/.ssh/known_hosts; \
      else \
        # Fetch GitHub's host keys using ssh-keyscan
        ssh-keyscan -t rsa,ecdsa,ed25519 github.com > /root/.ssh/known_hosts; \
      fi; \
      # Make sure the known_hosts file has proper permissions
      chmod 644 /root/.ssh/known_hosts; \
      # Set up SSH config to not require TTY and allow host key verification
      echo "Host github.com" > /root/.ssh/config && \
      echo "    HostName github.com" >> /root/.ssh/config && \
      echo "    User git" >> /root/.ssh/config && \
      echo "    IdentityFile /root/.ssh/id_ed25519" >> /root/.ssh/config && \
      echo "    StrictHostKeyChecking no" >> /root/.ssh/config && \
      echo "    BatchMode yes" >> /root/.ssh/config && \
      chmod 600 /root/.ssh/config; \
      # Print debug info
      echo "SSH setup complete. Config and known_hosts created:" && \
      ls -la /root/.ssh/ && \
      echo "Content of known_hosts:" && \
      cat /root/.ssh/known_hosts && \
      echo "Content of config:" && \
      cat /root/.ssh/config && \
      echo "Using SSH URL: ${REPO_URL_SSH}"; \
    else \
      echo "Using HTTPS for repository access: ${REPO_URL_HTTPS}"; \
    fi

# Clone the repository with the specified branch
WORKDIR /srswgemu2

# --- Use the COMMIT_SHA argument before cloning to invalidate cache ---
LABEL git_commit=${COMMIT_SHA}
# -------------------------------------------------------------------

# Set to "true" by the GHCR workflows to check out COMMIT_SHA after cloning
ARG PIN_TO_COMMIT_SHA=false

# Repository cloning with authentication support
RUN --mount=type=secret,id=deploy_key,target=/root/.ssh/id_ed25519.ro \
    --mount=type=secret,id=GIT_AUTH_TOKEN \
    echo "Debug: USE_SSH_KEY=$USE_SSH_KEY" && \
    echo "Debug: Setting up repository access" && \
    if [ "$USE_SSH_KEY" = "true" ] && [ -f "/root/.ssh/id_ed25519.ro" ]; then \
      echo "Using SSH for repository access" && \
      # Ensure SSH dir and known_hosts exist (might be redundant but safe)
      mkdir -p /root/.ssh && \
      cp /root/.ssh/id_ed25519.ro /root/.ssh/id_ed25519 && \
      chmod 600 /root/.ssh/id_ed25519 && \
      # Ensure known_hosts exists and has right permissions if SSH is used
      if [ ! -f "/root/.ssh/known_hosts" ]; then \
         echo "Creating known_hosts for SSH"; \
         # Add GitHub's host keys (or use ssh-keyscan as above)
         echo "github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=" > /root/.ssh/known_hosts && \
         echo "github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=" >> /root/.ssh/known_hosts && \
         echo "github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl" >> /root/.ssh/known_hosts && \
         chmod 644 /root/.ssh/known_hosts; \
      fi; \
      # Clone using SSH URL defined by ARG
      git clone -b ${BRANCH} ${REPO_URL_SSH} .; \
    elif [ -f "/run/secrets/GIT_AUTH_TOKEN" ]; then \
      echo "Using authenticated HTTPS for repository access" && \
      GIT_TOKEN=$(cat /run/secrets/GIT_AUTH_TOKEN) && \
      # Clone using HTTPS with token, URL defined by ARG
      git clone -b ${BRANCH} "https://x-access-token:${GIT_TOKEN}@github.com/swgsremu/srswgemu2.git" .; \
    else \
      echo "Using public HTTPS for repository access" && \
      # Clone using public HTTPS URL defined by ARG
      git clone -b ${BRANCH} "${REPO_URL_HTTPS}" .; \
    fi && \
    # Pin the build to the workflow commit so the SHA image tag is trustworthy.
    # Opt-in via PIN_TO_COMMIT_SHA so the existing Docker Hub workflows keep
    # building the branch tip exactly as before.
    if [ "${PIN_TO_COMMIT_SHA}" = "true" ] && [ -n "${COMMIT_SHA}" ] && [ "${COMMIT_SHA}" != "unknown" ]; then \
      echo "Checking out specific commit: ${COMMIT_SHA}" && \
      git checkout "${COMMIT_SHA}"; \
    fi && \
    echo "Repository source is ready for build"

# Run the build process in correct working directory
WORKDIR /srswgemu2/MMOCoreORB

# Setup required environment and run the build
# This layer depends on the cloned source code, so it should rebuild if the clone step rebuilt
RUN git submodule init && git submodule update && \
    # Run make from the MMOCoreORB directory with CMAKE_ARGS for INCLUDE_DPP
    CC=clang-19 CXX=clang++-19 make ${BUILD_TYPE} CMAKE_ARGS="-DINCLUDE_DPP=${INCLUDE_DPP}"

# Build CSR Monitor Plugin (optional - only if exists)
WORKDIR /srswgemu2
RUN if [ -d "plugins/csr-monitor" ] && [ -f "plugins/csr-monitor/build.sh" ]; then \
        echo "Building CSR Monitor plugin..." && \
        cd plugins/csr-monitor && \
        ./build.sh && \
        echo "CSR Monitor plugin built successfully"; \
    else \
        echo "CSR Monitor plugin not found, skipping..."; \
    fi && \
    # Always create the plugins directory to ensure COPY doesn't fail
    mkdir -p /srswgemu2/MMOCoreORB/bin/plugins

# ---------------------------------------------------------------------
# --- Runtime Stage ---
# ---------------------------------------------------------------------
FROM debian:bookworm

ARG DEBIAN_FRONTEND=noninteractive

# Install runtime dependencies
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
    default-libmysqlclient-dev \
    liblua5.3-dev \
    libdb5.3 \
    libssl3 \
    libssl-dev \
    mariadb-server \
    mariadb-client \
    default-jre \
    libboost-system1.74.0 \
    libboost-thread1.74.0 \
    libboost-program-options1.74.0 \
    libboost-atomic1.74.0 \
    libjemalloc2 \
    libatomic1 \
    rsync \
    gdb \
    procps \
    vim \
    binutils \
    tmux \
    libhiredis0.14 \
    && rm -rf /var/lib/apt/lists/*

# Set environment variables
ARG TRE_PATH=/home/swgemu/tre
ENV RUN_USER=swgemu \
    HOME_DIR=/home/swgemu \
    TRE_PATH=${TRE_PATH} \
    TZ=Etc/UTC \
    LANG=C.UTF-8 \
    PORT_GROUP=44

ENV STATUSPORT=${PORT_GROUP}455 \
    LOGINPORT=${PORT_GROUP}453 \
    PINGPORT=${PORT_GROUP}462 \
    ZONESERVERPORT=${PORT_GROUP}463

# Expose required ports
EXPOSE ${STATUSPORT}/tcp ${LOGINPORT}/udp ${PINGPORT}/udp ${ZONESERVERPORT}/udp

# Create user and directories
RUN useradd -m -d ${HOME_DIR} -s /bin/bash ${RUN_USER} && \
    mkdir -p ${HOME_DIR}/bin ${HOME_DIR}/MMOCoreORB/bin ${HOME_DIR}/tre ${HOME_DIR}/log && \
    mkdir -p /var/run/mysqld && \
    chown -R mysql:mysql /var/run/mysqld && \
    chown -R ${RUN_USER}:${RUN_USER} ${HOME_DIR}

# Create the databases directory with proper permissions before declaring it as a volume
# This is critical for Berkeley DB to work properly across container restarts
RUN mkdir -p ${HOME_DIR}/MMOCoreORB/bin/databases && \
    chown -R ${RUN_USER}:${RUN_USER} ${HOME_DIR}/MMOCoreORB/bin/databases && \
    chmod -R 777 ${HOME_DIR}/MMOCoreORB/bin/databases

# Create volumes for persistence (mapped via docker-compose)
VOLUME ["/var/lib/mysql", "${HOME_DIR}/tre", "${HOME_DIR}/MMOCoreORB/bin/databases"]

# Set up MariaDB to store data in persistent volume (/var/lib/mysql is standard)
RUN mkdir -p /var/lib/mysql && \
    chown -R mysql:mysql /var/lib/mysql && \
    # Allow connections from any IP inside the container network
    sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy built core3 binary from its location in the builder stage
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/core3 ${HOME_DIR}/MMOCoreORB/bin/

# Create plugins directory and copy any built plugins
# We create the directory in builder stage first to ensure COPY doesn't fail
RUN mkdir -p ${HOME_DIR}/MMOCoreORB/bin/plugins
# Copy the plugins directory (which now always exists, even if empty)
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/plugins/ ${HOME_DIR}/MMOCoreORB/bin/plugins/

# Copy configuration files and scripts (excluding config-local.lua which might be mounted)
RUN mkdir -p ${HOME_DIR}/MMOCoreORB/bin/conf/ ${HOME_DIR}/MMOCoreORB/bin/conf/custom/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/adminusers.lst ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/bannedusers.lst ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/config.lua ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/core3engine_windows.lua ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/example-ServerEventAutomationConfig.lua ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/features.lua ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/motd.txt ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/rev.txt ${HOME_DIR}/MMOCoreORB/bin/conf/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/conf/webusers.lst ${HOME_DIR}/MMOCoreORB/bin/conf/

# Copy custom config
COPY --chown=${RUN_USER}:${RUN_USER} config.lua ${HOME_DIR}/MMOCoreORB/bin/conf/custom/

COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/bin/scripts/ ${HOME_DIR}/MMOCoreORB/bin/scripts/
COPY --from=builder --chown=${RUN_USER}:${RUN_USER} /srswgemu2/MMOCoreORB/sql/ ${HOME_DIR}/MMOCoreORB/sql/

# Add entrypoint script (config.lua should be mounted via docker-compose)
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Copy GDB settings for crash handling
COPY --chown=${RUN_USER}:${RUN_USER} gdb_settings /home/swgemu/gdb_settings

# Create volumes for persistence (mapped via docker-compose)
VOLUME ["/var/lib/mysql", "${HOME_DIR}/tre"]

# Ensure proper permissions for conf directory just in case
RUN chown -R ${RUN_USER}:${RUN_USER} ${HOME_DIR}/MMOCoreORB/bin/conf

COPY --from=builder /usr/lib/libdpp.so* /usr/lib/
RUN ldconfig

WORKDIR ${HOME_DIR}
USER ${RUN_USER}

ENTRYPOINT ["/entrypoint.sh"]
