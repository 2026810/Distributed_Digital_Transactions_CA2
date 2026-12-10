#!/usr/bin/env bash
set -e

# Navigate to the Scripts directory regardless of where run.sh is called from
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=========================================="
echo " Starting UrbanMoveTaxi Blockchain Check  "
echo "=========================================="

# Use the local .venv Python if available (Windows or Linux/macOS), otherwise fallback to system Python
if [ -f "$PROJECT_ROOT/.venv/Scripts/python.exe" ]; then
    "$PROJECT_ROOT/.venv/Scripts/python.exe" "$SCRIPT_DIR/interact.py"
elif [ -f "$PROJECT_ROOT/.venv/bin/python" ]; then
    "$PROJECT_ROOT/.venv/bin/python" "$SCRIPT_DIR/interact.py"
else
    python3 "$SCRIPT_DIR/interact.py" 2>/dev/null || python "$SCRIPT_DIR/interact.py"
fi
