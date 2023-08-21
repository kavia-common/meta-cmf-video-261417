FILESEXTRAPATHS_prepend := "${THISDIR}/files:"
SRC_URI += "file://community_defaults.json"
SRC_URI += "file://0001_multi_user_target_added_to_parodus_service.patch;apply=no"
SRC_URI += "file://0002_Change_DNS_text_URL_inside_startparodus_script.patch;apply=no"
inherit coverity

DEPENDS_append_hybrid = " netsrvmgr"
RDEPENDS_${PN}_append_hybrid += " netsrvmgr"

EXTRA_OECONF += " --enable-ble-tile-profile"
DEPENDS_append += " ${@bb.utils.contains('DISTRO_FEATURES', 'bluetooth',' bluetooth-leappmgr', '',d)}"
RDEPENDS_${PN}_append  += " ${@bb.utils.contains('DISTRO_FEATURES', 'bluetooth',' bluetooth-leappmgr', '',d)}"

DEPENDS_remove_ipclient = "storagemanager"
DEPENDS_remove_ipclient = "tr69agent-headers"

CPPFLAGS_remove_ipclient = "-DMEDIA_CLIENT"

PACKAGECONFIG_remove_ipclient = "sdcard"

do_tr69hostif_patches() {
    cd ${S}
    if [ ! -e patch_applied ]; then
        bbnote "Patching 0001_multi_user_target_added_to_parodus_service.patch"
        patch -p1 < ${WORKDIR}/0001_multi_user_target_added_to_parodus_service.patch
        bbnote "Patching 0002_Change_DNS_text_URL_inside_startparodus_script.patch"
        patch -p1 < ${WORKDIR}/0002_Change_DNS_text_URL_inside_startparodus_script.patch
        touch patch_applied
    fi
}
addtask tr69hostif_patches after do_unpack do_patch before do_configure

do_install_append () {
   install -m 0755 ${WORKDIR}/community_defaults.json  ${D}${sysconfdir}/partners_defaults.json
   sed -i 's|"ServerIP":.*|"ServerIP": "http://52.88.248.43:8080",|g' ${D}${sysconfdir}/webpa_cfg.json
}
