#!/bin/sh
set -eu

DATA_DIR="${APP_DATA_DIR:-/data}"
SEED_DB="/seed/franchise_database.db"
TARGET_DB="${DATA_DIR}/franchise_database.db"

mkdir -p "$DATA_DIR"

# Copy the supplied database into the persistent Docker volume only once.
# Existing database data is never overwritten on container restart.
if [ ! -f "$TARGET_DB" ] && [ -f "$SEED_DB" ]; then
    echo "Initializing persistent database from supplied project database..."
    cp "$SEED_DB" "$TARGET_DB"
fi

MODE="${AI_MODE:-off}"

# Resolve automatic mode on NVIDIA hosts. Apple Silicon Macs use CPU mode.
if [ "$MODE" = "auto" ]; then
    if command -v nvidia-smi >/dev/null 2>&1; then
        GPU_MEM="$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -n 1 || true)"
        if [ -n "$GPU_MEM" ] && [ "$GPU_MEM" -ge 12000 ]; then
            MODE="full"
        elif [ -n "$GPU_MEM" ] && [ "$GPU_MEM" -ge 4000 ]; then
            MODE="lite"
        else
            MODE="off"
        fi
    else
        MODE="off"
    fi
fi

case "$MODE" in
    full|lite|off)
        ;;
    *)
        echo "Invalid AI_MODE '$MODE'. Use auto, full, lite, or off." >&2
        exit 1
        ;;
esac

export AI_MODE="$MODE"
echo "Starting FranchiseOps with AI_MODE=$AI_MODE"
exec "$@"
