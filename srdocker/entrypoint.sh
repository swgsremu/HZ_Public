#!/bin/bash
set -e

# Define HOME_DIR if not defined
: ${HOME_DIR:=/home/swgemu}

# Check for TRE files
if [ -z "$(ls -A $HOME_DIR/tre)" ]; then
    echo ">>> WARNING: No TRE files found in the mounted volume."
    echo ">>> Please mount a volume with TRE files to $HOME_DIR/tre"
fi

# No need to start MariaDB as it's running in a separate container

# Use TRE_PATH environment variable if set, otherwise default to /home/swgemu/tre
: ${TRE_PATH:=/home/swgemu/tre}
echo ">>> Using TRE files path: $TRE_PATH"

# Count number of TRE files in the tre directory for validation only
TRE_COUNT=$(find "$TRE_PATH" -name "*.tre" | wc -l)

# Ensure the databases directory exists with proper permissions
# The key fix for the Berkeley DB permission issue
echo ">>> Setting up databases directory"
mkdir -p $HOME_DIR/MMOCoreORB/bin/databases
chmod -R 777 $HOME_DIR/MMOCoreORB/bin/databases

# Verify database directory permissions after setup
ls -la $HOME_DIR/MMOCoreORB/bin/databases
if [ ! -w "$HOME_DIR/MMOCoreORB/bin/databases" ]; then
    echo ">>> WARNING: databases directory is not writable!"
    exit 1
fi

echo ">>> Creating navmeshes directory"
mkdir -p $HOME_DIR/MMOCoreORB/bin/navmeshes
chmod 777 $HOME_DIR/MMOCoreORB/bin/navmeshes 2>/dev/null || true
# Check if directory is writable
if [ ! -w "$HOME_DIR/MMOCoreORB/bin/navmeshes" ]; then
    echo ">>> WARNING: navmeshes directory is not writable. Some functionality may be limited."
fi

# Ensure log directory exists with proper permissions
mkdir -p $HOME_DIR/MMOCoreORB/bin/log
chmod 777 $HOME_DIR/MMOCoreORB/bin/log 2>/dev/null || true
# Check if directory is writable
if [ ! -w "$HOME_DIR/MMOCoreORB/bin/log" ]; then
    echo ">>> WARNING: log directory is not writable. Some functionality may be limited."
fi

# Make sure config.lua has proper permissions
if [ -f "$HOME_DIR/MMOCoreORB/bin/conf/config.lua" ]; then
  # Skip chown, just try to make it writable
  chmod 644 $HOME_DIR/MMOCoreORB/bin/conf/config.lua 2>/dev/null || true
  if [ ! -w "$HOME_DIR/MMOCoreORB/bin/conf/config.lua" ]; then
    echo ">>> WARNING: config.lua is not writable. Configuration changes may not persist."
  fi
fi

# Ensure custom config directory exists and has proper permissions
if [ -d "$HOME_DIR/MMOCoreORB/bin/conf/custom" ]; then
  chmod 755 $HOME_DIR/MMOCoreORB/bin/conf/custom 2>/dev/null || true
  if [ -f "$HOME_DIR/MMOCoreORB/bin/conf/custom/config.lua" ]; then
    chmod 644 $HOME_DIR/MMOCoreORB/bin/conf/custom/config.lua 2>/dev/null || true
  fi
fi

# Run the server using tmux
if ! command -v tmux &> /dev/null; then
  echo ">>> ERROR: tmux is not installed. Please ensure tmux is installed in the container."
  exit 1
fi

# Start the server in a tmux session named 'core3'
TMUX_SESSION="core3"
if tmux has-session -t "$TMUX_SESSION" 2>/dev/null; then
  echo ">>> tmux session '$TMUX_SESSION' already exists. Killing it first."
  tmux kill-session -t "$TMUX_SESSION"
fi

echo ">>> Starting SWGEmu Core3 server in tmux session '$TMUX_SESSION' with gdb..."
tmux new-session -d -s "$TMUX_SESSION" "cd $HOME_DIR/MMOCoreORB/bin && gdb -ex 'run reloadstrings' ./core3"

# Redirect tmux output to Docker logs for Dozzle
tmux pipe-pane -t "$TMUX_SESSION:0" -o 'cat >> /proc/1/fd/1'

echo ">>> To attach to the server console, use: tmux attach -t $TMUX_SESSION"

# Keep container running even if the server crashes
echo ">>> Container will stay alive even if server crashes"
exec tail -f /dev/null
