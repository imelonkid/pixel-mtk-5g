#!/system/bin/sh
# ==============================================================================
# pixel-mtk-5g - Uninstaller
#
# Cleanly removes only the XML block injected by pixel-mtk-5g from all per-SIM
# carrierconfig-*.xml files and reloads com.android.phone if modified.
# ==============================================================================

CFG_DIR="/data/user_de/0/com.android.phone/files"
LOG_FILE="/data/adb/pixel_mtk_5g-uninstall.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" >> "$LOG_FILE"
}

log "===== pixel-mtk-5g uninstall started ====="

CLEANED=0
if [ -d "$CFG_DIR" ]; then
    for f in "$CFG_DIR"/carrierconfig-*.xml; do
        [ -f "$f" ] || continue
        case "$f" in
            *nosim*) continue ;;
        esac
        grep -q 'PIXEL_MTK_5G_START' "$f" 2>/dev/null || continue

        OWNER=$(stat -c '%u:%g' "$f" 2>/dev/null)
        MODE=$(stat -c '%a' "$f" 2>/dev/null)
        TMP="$f.tmp_pmtk5g_clean"

        awk '
            /<!--PIXEL_MTK_5G_START/ { skip = 1; next }
            /<!--PIXEL_MTK_5G_END-->/ { skip = 0; next }
            skip { next }
            { print }
        ' "$f" > "$TMP" 2>/dev/null

        if [ -s "$TMP" ] && grep -q '</bundle>' "$TMP" 2>/dev/null; then
            [ -n "$OWNER" ] && chown "$OWNER" "$TMP" 2>/dev/null
            [ -n "$MODE" ] && chmod "$MODE" "$TMP" 2>/dev/null
            if mv "$TMP" "$f" 2>/dev/null; then
                restorecon "$f" 2>/dev/null
                CLEANED=$((CLEANED + 1))
                log "Cleaned: ${f##*/}"
            else
                rm -f "$TMP"
                log "Failed to replace: ${f##*/}"
            fi
        else
            rm -f "$TMP"
            log "Validation failed, skipped: ${f##*/}"
        fi
    done
else
    log "CarrierConfig directory not found: $CFG_DIR"
fi

log "Cleaned files: $CLEANED"

if [ "$CLEANED" -gt 0 ]; then
    PHONE_PID=$(pidof com.android.phone)
    if [ -n "$PHONE_PID" ]; then
        log "Reloading com.android.phone (pid=$PHONE_PID) to prevent stale cache writeback"
        kill "$PHONE_PID" 2>/dev/null
    fi
fi

log "===== pixel-mtk-5g uninstall finished ====="
