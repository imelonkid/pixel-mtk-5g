#!/system/bin/sh
# ==============================================================================
# pixel-mtk-5g - Boot Service
#
# Idempotently injects minimal AOSP CarrierConfig XML keys (5G SA+NSA & VoLTE)
# into per-SIM carrierconfig-*.xml files for MediaTek-based Pixel 11+ devices.
#
# Design constraints:
#   - Zero system.prop overrides (no legacy Qualcomm/Exynos radio props)
#   - Zero country/region spoofing (no gsm.*.iso-country=us)
#   - VoWiFi & VoNR are intentionally NOT force-enabled
#   - Only reloads com.android.phone when a new unpatched SIM file is modified
# ==============================================================================

MODDIR=${0%/*}
LOG_FILE="$MODDIR/log.txt"
LOCK_FILE="$MODDIR/service.lock"
CFG_DIR="/data/user_de/0/com.android.phone/files"
MARKER_VERSION="V2"
MARKER_START="<!--PIXEL_MTK_5G_START:${MARKER_VERSION}-->"
MARKER_END="<!--PIXEL_MTK_5G_END-->"

# Rotate log if > 512 KB
LOG_SIZE=$(stat -c %s "$LOG_FILE" 2>/dev/null)
[ -n "$LOG_SIZE" ] && [ "$LOG_SIZE" -gt 524288 ] && mv "$LOG_FILE" "$LOG_FILE.bak"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" >> "$LOG_FILE"
}

# Prevent overlapping executions
if [ -f "$LOCK_FILE" ]; then
    log "Lock exists, exiting."
    exit 0
fi
touch "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# 1. Wait for Android boot completion
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done
log "===== pixel-mtk-5g boot service started ====="

# 2. Wait briefly for telephony to finish initializing per-SIM XML files
sleep 15

if [ ! -d "$CFG_DIR" ]; then
    log "CarrierConfig directory not found: $CFG_DIR"
    exit 0
fi

# Minimal AOSP CarrierConfig XML block
CFG_BLOCK="$MODDIR/.carrierconfig_block.xml"
cat > "$CFG_BLOCK" <<EOF
${MARKER_START}
<boolean name="carrier_volte_available_bool" value="true" />
<boolean name="editable_enhanced_4g_lte_bool" value="true" />
<boolean name="hide_enhanced_4g_lte_bool" value="false" />
<boolean name="carrier_supports_ss_over_ut_bool" value="true" />
<int-array name="carrier_nr_availabilities_int_array" num="2"><item value="1" /><item value="2" /></int-array>
${MARKER_END}
EOF

PATCHED=0
SKIPPED=0
TOTAL=0

for f in "$CFG_DIR"/carrierconfig-*.xml; do
    [ -f "$f" ] || continue
    case "$f" in
        *nosim*) continue ;;
    esac
    TOTAL=$((TOTAL + 1))

    # Idempotency check: skip if already patched with current version
    if grep -q "$MARKER_START" "$f" 2>/dev/null && grep -q "$MARKER_END" "$f" 2>/dev/null; then
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    # Verify XML structure before touching
    if ! grep -q '</bundle>' "$f" 2>/dev/null; then
        log "Skip (missing </bundle>): ${f##*/}"
        continue
    fi

    OWNER=$(stat -c '%u:%g' "$f" 2>/dev/null)
    MODE=$(stat -c '%a' "$f" 2>/dev/null)
    TMP="$f.tmp_pmtk5g"

    awk -v blockfile="$CFG_BLOCK" '
        BEGIN {
            while ((getline line < blockfile) > 0) blk = blk line "\n"
            close(blockfile)
        }
        /<!--PIXEL_MTK_5G_START/ { skip = 1; next }
        /<!--PIXEL_MTK_5G_END-->/ { skip = 0; next }
        skip { next }
        /<\/bundle>/ && !done { printf "%s", blk; done = 1 }
        { print }
    ' "$f" > "$TMP" 2>/dev/null

    if [ -s "$TMP" ] && grep -q '</bundle>' "$TMP" 2>/dev/null && grep -q "$MARKER_START" "$TMP" 2>/dev/null; then
        [ -n "$OWNER" ] && chown "$OWNER" "$TMP" 2>/dev/null
        [ -n "$MODE" ] && chmod "$MODE" "$TMP" 2>/dev/null
        if mv "$TMP" "$f" 2>/dev/null; then
            restorecon "$f" 2>/dev/null
            PATCHED=$((PATCHED + 1))
            log "Patched: ${f##*/}"
        else
            rm -f "$TMP"
            log "Failed to replace: ${f##*/}"
        fi
    else
        rm -f "$TMP"
        log "Validation failed, preserved original: ${f##*/}"
    fi
done

rm -f "$CFG_BLOCK"
log "Summary: total=$TOTAL, patched=$PATCHED, already_patched=$SKIPPED"

# 3. Reload telephony & IMS stack ONLY if at least one new SIM file was modified
#    Note: com.android.imsstack must also be restarted alongside com.android.phone,
#    otherwise ImsSmsImpl.mSmsTL stays null until the next reboot.
if [ "$PATCHED" -gt 0 ]; then
    PHONE_PID=$(pidof com.android.phone)
    IMS_PID=$(pidof com.android.imsstack)
    if [ -n "$PHONE_PID" ]; then
        log "New SIM config injected; reloading com.android.phone (pid=$PHONE_PID)"
        kill "$PHONE_PID" 2>/dev/null
    else
        log "com.android.phone not running yet; will pick up config on start."
    fi
    if [ -n "$IMS_PID" ]; then
        log "Reloading com.android.imsstack (pid=$IMS_PID) so IMS SMS transport re-initializes"
        kill "$IMS_PID" 2>/dev/null
    fi
else
    log "No new SIM files needed patching; skipping telephony reload."
fi

log "===== pixel-mtk-5g boot service finished ====="
