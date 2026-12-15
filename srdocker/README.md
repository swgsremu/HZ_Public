# SWGEmu Docker Container

This directory contains Docker configuration for building and running SRSWGEmu2 server using Docker Compose with separate services for the database and game server.

## CSR Integration Setup

The game server now includes CSR (Customer Service Representative) integration for real-time monitoring and management through a web UI.

### Quick Setup:

1. **Copy the example environment file**:
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` and set the Redis password**:
   ```
   REDIS_PASSWORD=your-secure-redis-password
   ```
   **Important**: This password MUST match the `REDIS_PASSWORD` in your web UI's `.env` file.

3. **Start the services** (the Redis service is included):
   ```bash
   docker compose up -d
   ```

The CSR integration provides:
- Real-time chat monitoring across all channels
- Admin command logging and history
- Remote command execution from web UI
- Player activity tracking

By default, verbose CSR/plugin event logging is disabled. To enable targeted logging:
- Set `Core3.PluginEventLogging = true` in `config.lua` to log plugin/event dispatch details.
- For the CSR monitor plugin specifically, export environment variables before starting the server:
  - `CSR_MONITOR_DEBUG_LOGGING=1` to enable plugin debug logs
  - `CSR_MONITOR_LOG_CHAT=1` to log chat messages to Redis
  - `CSR_MONITOR_LOG_ACTIONS=1` to log player actions
  - `CSR_MONITOR_LOG_COMMANDS=1` to log admin commands

Redis is automatically configured and will connect to the CSR web UI for real-time updates.

## Docker Setup Architecture

The Docker setup uses a multi-stage build approach:

1. **Builder Stage**: Based on Debian Bookworm, installs all build dependencies including LLVM 19 (clang19), clones the repository with the specified branch, and builds the SWGEmu server.

2. **Runtime Stage**: Starts with a clean Debian Bookworm image, installs only the runtime dependencies, and copies the built binaries from the builder stage for a smaller, optimized production image.

## Features

- Multi-stage build for smaller production images
- Support for building any branch of the repository
- Automatic MariaDB database initialization
- Persistent database storage
- Volume mapping for TRE files
- Configurable build types (debug, release, debugoptimized)
- GitHub Actions workflow for automated builds

## Requirements

- Docker and Docker Compose
- SWG TRE files (must be provided separately)
- GitHub repository access (for automated builds via GitHub Actions)

## Port Configuration

The container exposes the following ports:
- 44455/tcp: Status port
- 44453/udp: Login port
- 44462/udp: Ping port
- 44463/udp: Zone server port

## Step-by-Step Local Build Instructions

1. Navigate to the `srdocker` directory:
   ```bash
   cd /home/thomas/Documents/github/private/Core3/srdocker
   ```

2. Build the Docker image using your SSH key:
   ```bash
   docker build \
     --build-arg USE_SSH_KEY=true \
     --secret id=deploy_key,src=/home/thomas/.ssh/id_ed25519 \
     -t srswgemu2:local .
   ```

3. For a more customized build, you can use additional build arguments:
   ```bash
   docker build \
     --build-arg BRANCH=your-branch \
     --build-arg BUILD_TYPE=build-ninja-debugoptimized \
     --build-arg USE_SSH_KEY=true \
     --secret id=deploy_key,src=/home/thomas/.ssh/id_ed25519 \
     -t your-username/srswgemu2:your-tag .
   ```

   Available build arguments:
   - `BRANCH`: The Git branch to build (default: unstable)
   - `BUILD_TYPE`: Build configuration type (options: build-ninja-debug, build-ninja-release, build-ninja-debugoptimized)
   - `USE_SSH_KEY`: Whether to use SSH for repository access (true/false, default: false)

## Running the Container

1. Set up your environment variables (or use the defaults):
   ```bash
   # Database storage location
   export DB_DATA_PATH=/home/thomas/Documents/swgemu_db
   # TRE files location
   export TRE_FILES_PATH=/home/thomas/Documents/tre
   # Docker image settings
   export DOCKER_USERNAME=thomasholter
   export DOCKER_TAG=latest
   # Optional: SSH key for building
   export SSH_KEY_PATH=~/.ssh/id_ed25519
   ```

2. Make sure your TRE files are in the specified TRE_FILES_PATH directory.

3. The docker-compose.yml is already configured with two services:
   - mariadb: Database server
   - srswgemu: Game server

   Key features:
   - MariaDB configured with UTF8MB4 and native password authentication
   - Automatic database creation with name 'swgemu'
   - All necessary ports exposed (44455/tcp, 44453/udp, 44462/udp, 44463/udp)
   - Volume mounts for database, TRE files, and config

4. Start the containers:
   ```bash
   docker compose up -d
   ```

5. View logs to monitor startup:
   ```bash
   # View all logs
   docker compose logs -f
   # View specific service logs
   docker compose logs -f mariadb
   docker compose logs -f srswgemu
   ```

## Configuration

The setup uses environment variables to configure various aspects of the deployment:

1. **Database Configuration**:
   - `DB_DATA_PATH`: Location for MariaDB data (default: /home/thomas/Documents/swgemu_db)
   - Database credentials are set in docker-compose.yml:
     ```
     MARIADB_DATABASE: swgemu
     MARIADB_USER: swgemu
     MARIADB_PASSWORD: 123456
     MARIADB_ROOT_PASSWORD: root_password
     ```

2. **Game Server Configuration**:
   - `TRE_FILES_PATH`: Location of your SWG TRE files (default: /home/thomas/Documents/tre)
   - `CONFIG_FILE`: Path to config.lua (default: ./config.lua)
   - `DOCKER_USERNAME`: Docker Hub username (default: thomasholter)
   - `DOCKER_TAG`: Docker image tag (default: latest)

3. **Build Configuration**:
   - `SSH_KEY_PATH`: Path to SSH key for repository access (default: ~/.ssh/id_ed25519)

You can override any of these settings by setting the environment variables before running docker compose:

```bash
TRE_FILES_PATH=/path/to/tre \
DB_DATA_PATH=/path/to/db \
CONFIG_FILE=./custom-config.lua \
docker compose up -d
```

## Container Startup Process

When you run `docker compose up -d`, two containers are started:

1. **MariaDB Container (srswgemu-db)**:
   - Initializes with UTF8MB4 character set and collation
   - Creates the `swgemu` database and user automatically
   - Stores data persistently in the specified `DB_DATA_PATH`
   - Exposes port 3306 for database connections

2. **SWGEmu Container (srswgemu)**:
   - Waits for MariaDB to be ready (depends_on configuration)
   - Uses the mounted config.lua file
   - Connects to the MariaDB container using service name 'mariadb'
   - Loads TRE files from the mounted TRE_FILES_PATH
   - Exposes all necessary game ports (44455, 44453, 44462, 44463)

## GitHub Actions Workflow

A GitHub Actions workflow file is already set up in the repository. To use it, add the following secrets to your GitHub repository:

- `DOCKERHUB_USERNAME`: Your Docker Hub username
- `DOCKERHUB_TOKEN`: Your Docker Hub access token
- `DEPLOY_KEY`: A deploy key with read access to the repository (see section below on creating deploy keys)

The workflow can be triggered manually from the GitHub Actions tab, allowing you to select which branch to build.

## Setting Up Deploy Keys

Deploy keys are SSH keys that grant access to a single repository. They're ideal for CI/CD workflows as they:
- Are repository-specific (improving security)
- Can be managed by any repository admin
- Aren't tied to any specific user account

### Security Warning ⚠️

**NEVER commit private SSH keys to a Git repository:**
- It creates a severe security vulnerability
- Even if deleted later, keys remain in the Git history
- Anyone with repository access could extract and use the key

### Creating a Deploy Key (Safely)

1. Generate a dedicated SSH key for deployment in a safe location (not in the repository):
   ```bash
   # Create a temporary directory outside your repo
   mkdir -p ~/temp_keys && cd ~/temp_keys
   
   # Generate the deploy key
   ssh-keygen -t ed25519 -C "deploy-key-srswgemu2" -f ./deploy_key
   ```
   **Important:** Do not add a passphrase as this is for automated processes.

2. Add the public key to your GitHub repository:
   - Go to your repository on GitHub
   - Navigate to Settings > Deploy keys > Add deploy key
   - Enter a descriptive title like "Docker Build Key"
   - Paste the contents of the `deploy_key.pub` file
   - Select "Allow read access" (or "Allow write access" if needed)
   - Click Add key

3. Add the private key as a GitHub repository secret:
   - Go to your repository on GitHub
   - Navigate to Settings > Secrets and variables > Actions
   - Click New repository secret
   - Name it `DEPLOY_KEY`
   - Paste the contents of the `deploy_key` file (the private key)
   - Click Add secret
   
4. Delete the local private key file once it's stored as a secret:
   ```bash
   # Securely delete the files
   rm -P ~/temp_keys/deploy_key*
   rmdir ~/temp_keys
   ```

## Troubleshooting

- **No TRE Files**: If you see a warning about missing TRE files, ensure they are correctly placed in the volume mounted to `/home/swgemu/tre`
- **Database Connection Issues**: Check if the MariaDB server is running inside the container with `docker exec -it <container_name> sudo service mariadb status`
- **Server Not Starting**: View the container logs with `docker logs <container_name>` to identify any startup issues

## Volumes

- `/var/lib/mysql`: Database data (persistent between container restarts)
- `/home/swgemu/tre`: TRE files needed by the server (must be provided externally)
