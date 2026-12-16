
#!/usr/bin/env bash

# Exit immediately on errors, undefined variables, and failed pipelines.
set -Eeuo pipefail

# Resolve project directories.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SRC_DIR="$PROJECT_ROOT/src"

ERRORS=0

# Print successful validation.
pass() {
    echo "[PASS] $1"
}

# Print failed validation.
fail() {
    echo "[FAIL] $1"
    ERRORS=$((ERRORS + 1))
}

# Check whether a file exists and is not empty.
check_file() {
    local file="$1"
    local description="$2"

    if [[ -f "$file" && -s "$file" ]]; then
        pass "$description"
    else
        fail "$description"
    fi
}

# Check whether a file contains a required pattern.
check_pattern() {
    local file="$1"
    local pattern="$2"
    local description="$3"

    if [[ -r "$file" ]] && grep -Eiq -- "$pattern" "$file"; then
        pass "$description"
    else
        fail "$description"
    fi
}

echo "=================================="
echo "       WEBSITE VALIDATION"
echo "=================================="

# Check required files.
check_file "$SRC_DIR/index.html" "HTML file exists and is not empty"
check_file "$SRC_DIR/css/style.css" "CSS file exists and is not empty"

# Validate HTML structure.
if [[ -r "$SRC_DIR/index.html" ]]; then
    check_pattern "$SRC_DIR/index.html" '<html[^>]*>' "HTML opening tag exists"
    check_pattern "$SRC_DIR/index.html" '<head>' "HTML head section exists"
    check_pattern "$SRC_DIR/index.html" '<title>[^<]+' "Page title exists"
    check_pattern "$SRC_DIR/index.html" '<body>' "HTML body section exists"
    check_pattern "$SRC_DIR/index.html" '</html>' "HTML closing tag exists"

    # Check stylesheet reference.
    check_pattern "$SRC_DIR/index.html" '<link[^>]+href=["\x27]css/style\.css["\x27]' \
        "CSS stylesheet is linked"
fi

echo "=================================="

# Decide whether validation succeeded.
if [[ "$ERRORS" -gt 0 ]]; then
    echo "Validation failed: $ERRORS error(s) found."
    exit 1
else
    echo "All validation checks passed!"
    exit 0
fi
