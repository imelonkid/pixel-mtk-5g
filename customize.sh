#!/system/bin/sh
# pixel-mtk-5g installer script (Magisk / KernelSU / APatch)

ui_print "********************************************"
ui_print "  pixel-mtk-5g (v1.0.0)"
ui_print "  Clean 5G (SA+NSA) & VoLTE for Pixel 11+"
ui_print "  Zero system.prop | Zero region spoofing"
ui_print "********************************************"
ui_print " "

DEVICE=$(getprop ro.product.device)
API=$(getprop ro.build.version.sdk)
ui_print "- Device codename: ${DEVICE:-unknown} (API ${API:-unknown})"

case "$DEVICE" in
    cubs|grizzly|kodiak|yogi)
        ui_print "- Verified MediaTek Pixel 11 series device."
        ;;
    *)
        ui_print "! Notice: '$DEVICE' is not in the tested Pixel 11 list."
        ui_print "  Continuing anyway (uses standard AOSP CarrierConfig XML)."
        ;;
esac

# Check for conflicting 5G / IMS modules
CONFLICTS=""
for MOD in /data/adb/modules/* /data/adb/modules_update/*; do
    [ -d "$MOD" ] || continue
    MOD_NAME="${MOD##*/}"
    [ -f "$MOD/disable" ] && continue
    [ -f "$MOD/remove" ] && continue
    case "$MOD_NAME" in
        Pixel_Enable_5G|pixel_ims_module|pixel_cn_ims5g|BypassRegionalPixel|wzl02)
            CONFLICTS="$CONFLICTS $MOD_NAME"
            ;;
    esac
done

if [ -n "$CONFLICTS" ]; then
    ui_print " "
    ui_print "! WARNING: Active conflicting IMS/5G module(s) detected:$CONFLICTS"
    ui_print "  Please uninstall or disable them to avoid system.prop or XML conflicts."
fi

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print " "
ui_print "- Installed clean AOSP CarrierConfig injector:"
ui_print "  * 5G (SA+NSA) & VoLTE enabled per SIM"
ui_print "  * No system.prop overrides"
ui_print "  * No gsm.*.iso-country spoofing"
ui_print "  * VoWiFi & VoNR left at system defaults"
ui_print " "
ui_print "- Reboot to activate. Logs: /data/adb/modules/pixel_mtk_5g/log.txt"
