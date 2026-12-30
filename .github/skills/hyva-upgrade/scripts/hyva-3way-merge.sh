#!/usr/bin/env bash
set -euo pipefail

BASE_VER="${1:?Error: Missing BASE_VERSION (e.g., 1.5.2)}"
TARGET_VER="${2:?Error: Missing TARGET_VERSION (e.g., 1.5.5)}"
THEME_ROOT="$(pwd)"

if [[ ! -f "${THEME_ROOT}/composer.json" ]] || ! grep -q '"hyva-themes/magento2-default-theme"' "${THEME_ROOT}/composer.json"; then
    echo "ERROR: Run this script from the root of the forked theme repository containing composer.json with the replace directive."
    exit 1
fi

WORK_DIR="$(mktemp -d /tmp/hyva-upgrade-XXXXXX)"
mkdir -p "${WORK_DIR}/base" "${WORK_DIR}/target"

echo "INFO: Fetching clean upstream hyva-themes/magento2-default-theme (${BASE_VER} and ${TARGET_VER})..."

if git ls-remote git@gitlab.hyva.io:hyva-themes/magento2-default-theme.git HEAD &>/dev/null; then
    echo "INFO: Using direct SSH access to gitlab.hyva.io..."
    git clone --bare --quiet git@gitlab.hyva.io:hyva-themes/magento2-default-theme.git "${WORK_DIR}/repo.git"
    BASE_TAG=$(git --git-dir="${WORK_DIR}/repo.git" tag -l "$BASE_VER" "v$BASE_VER" | head -n1)
    TARGET_TAG=$(git --git-dir="${WORK_DIR}/repo.git" tag -l "$TARGET_VER" "v$TARGET_VER" | head -n1)
    [[ -z "$BASE_TAG" ]] && { echo "ERROR: Tag for ${BASE_VER} not found in upstream repo."; exit 1; }
    [[ -z "$TARGET_TAG" ]] && { echo "ERROR: Tag for ${TARGET_VER} not found in upstream repo."; exit 1; }
    git --git-dir="${WORK_DIR}/repo.git" archive "$BASE_TAG" | tar -x -C "${WORK_DIR}/base"
    git --git-dir="${WORK_DIR}/repo.git" archive "$TARGET_TAG" | tar -x -C "${WORK_DIR}/target"
else
    echo "ERROR: SSH access to gitlab.hyva.io failed. Verify your SSH agent."
    exit 1
fi

diff -u "${WORK_DIR}/base/composer.json" "${WORK_DIR}/target/composer.json" > "${WORK_DIR}/upstream-composer.diff" || true
if [[ -f "${WORK_DIR}/base/web/tailwind/package.json" && -f "${WORK_DIR}/target/web/tailwind/package.json" ]]; then
    diff -u "${WORK_DIR}/base/web/tailwind/package.json" "${WORK_DIR}/target/web/tailwind/package.json" > "${WORK_DIR}/upstream-tailwind-package.diff" || true
fi

CONFLICTS=()
AUTO_MERGED=()
ADDED=()
SPECIAL_CASES=()

PROTECTED_FILES=(
    "composer.json"
    "registration.php"
    "theme.xml"
    "web/tailwind/package.json"
    "web/tailwind/package-lock.json"
    "web/css/styles.css"
    "web/tailwind/generated/hyva-source.css"
    "web/tailwind/generated/hyva-tokens.css"
)

is_protected() {
    local target_file="$1"
    for protected in "${PROTECTED_FILES[@]}"; do
        [[ "$target_file" == "$protected" ]] && return 0
    done
    return 1
}

ALL_FILES=$( (cd "${WORK_DIR}/base" && find . -type f; cd "${WORK_DIR}/target" && find . -type f) | sed 's|^\./||' | sort -u )

for FILE in $ALL_FILES; do
    if is_protected "$FILE"; then
        continue
    fi

    BASE_F="${WORK_DIR}/base/${FILE}"
    TARGET_F="${WORK_DIR}/target/${FILE}"
    OURS_F="${THEME_ROOT}/${FILE}"

    if [[ ! -f "$BASE_F" && -f "$TARGET_F" ]]; then
        if [[ ! -f "$OURS_F" ]]; then
            mkdir -p "$(dirname "$OURS_F")"
            cp "$TARGET_F" "$OURS_F"
            ADDED+=("$FILE")
        elif ! cmp -s "$OURS_F" "$TARGET_F"; then
            EMPTY_F="${WORK_DIR}/empty"
            touch "$EMPTY_F"
            git merge-file -L "STUDIORAZ_CUSTOM" -L "EMPTY_BASE" -L "HYVA_${TARGET_VER}" "$OURS_F" "$EMPTY_F" "$TARGET_F" || CONFLICTS+=("$FILE")
        fi
        continue
    fi

    if [[ -f "$BASE_F" && ! -f "$TARGET_F" ]]; then
        if [[ -f "$OURS_F" ]]; then
            if cmp -s "$BASE_F" "$OURS_F"; then
                rm "$OURS_F"
            else
                SPECIAL_CASES+=("DELETED_UPSTREAM_BUT_CUSTOMIZED: $FILE")
            fi
        fi
        continue
    fi

    if [[ -f "$BASE_F" && -f "$TARGET_F" ]]; then
        cmp -s "$BASE_F" "$TARGET_F" && continue

        if [[ ! -f "$OURS_F" ]]; then
            SPECIAL_CASES+=("MISSING_IN_FORK_BUT_UPDATED_UPSTREAM: $FILE")
            continue
        fi

        if git merge-file -L "STUDIORAZ_CUSTOM" -L "HYVA_${BASE_VER}" -L "HYVA_${TARGET_VER}" "$OURS_F" "$BASE_F" "$TARGET_F"; then
            AUTO_MERGED+=("$FILE")
        else
            CONFLICTS+=("$FILE")
        fi
    fi
done

echo "=================================================="
echo "HYVA 3-WAY MERGE COMPLETED"
echo "SANDBOX_DIR: ${WORK_DIR}"
echo "COMPOSER_DIFF: ${WORK_DIR}/upstream-composer.diff"
echo "TAILWIND_DIFF: ${WORK_DIR}/upstream-tailwind-package.diff"
echo "--------------------------------------------------"
echo "AUTO_MERGED_COUNT: ${#AUTO_MERGED[@]}"
echo "ADDED_FILES_COUNT: ${#ADDED[@]}"
echo "SPECIAL_CASES (${#SPECIAL_CASES[@]}):"
printf '  - %s\n' "${SPECIAL_CASES[@]:-NONE}"
echo "CONFLICT_FILES (${#CONFLICTS[@]}):"
printf '  - %s\n' "${CONFLICTS[@]:-NONE}"
echo "=================================================="