inherit breakpad-wrapper
inherit breakpad-logmapper
FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI_append = " \
    ${CMF_GITHUB_ROOT}/control-vendor-rdk;protocol=${CMF_GIT_PROTOCOL};branch=${CMF_GITHUB_MAIN_BRANCH};destsuffix=git/cpc;name=ctrlm-vendor \
"
SRCREV_ctrlm-vendor = "${AUTOREV}"

SRC_URI += "file://RCU-refactor-changes-added.patch;apply=no"
do_apply_patch_append() {
    cd ${S}
    if [ -e ${WORKDIR}/RCU-refactor-changes-added.patch ]; then
        if [ ! -e ctrlm_patch_applied ]; then
            bbnote "Patching RCU-refactor-changes-added.patch"
            patch -p1 < ${WORKDIR}/RCU-refactor-changes-added.patch
            touch ctrlm_patch_applied
        fi
    fi
}

DEPENDS_append = " ctrlm-headers"

EXTRA_OECONF_append = " --enable-cpc"
EXTRA_OECONF_append = " --enable-breakpad"
EXTRA_OECONF_append = " --enable-rf4ce-packet-analysis"

EXTRA_OECONF_append_dunfell = " --enable-dunfell-build"

EXTRA_OECONF_append = "${@bb.utils.contains('DISTRO_FEATURES', 'build_for_sky', ' --enable-ble', ' ', d)}"
DEPENDS_append = "${@bb.utils.contains('DISTRO_FEATURES', 'build_for_sky', ' libevdev', ' ', d)}"
LDFLAGS_append = "${@bb.utils.contains('DISTRO_FEATURES', 'build_for_sky', ' -levdev', ' ', d)}"

RDEPENDS_${PN}_append = "${@bb.utils.contains('DISTRO_FEATURES', 'build_for_sky', ' asbluetoothrcu', ' ', d)}"
CXXFLAGS_append = "${@bb.utils.contains('DISTRO_FEATURES', 'build_for_sky', ' -DCTRLM_NETWORK_BLE -DDEEPSLEEP_CLOSE_DB', '  -DCTRLM_HOST_DECRYPTION_NOT_SUPPORTED', d)}"

# Breakpad processname and logfile mapping
BREAKPAD_LOGMAPPER_PROCLIST = "controlMgr"
BREAKPAD_LOGMAPPER_LOGLIST = "ctrlm_log.txt"

TELEMETRY_SUPPORT = "true"

do_configure_append() {
    echo '{
    "voice" : {
    "url_src_ptt"                :  "avs://example.com",
    "server_hosts"               : [ "*localhost.test" ]
    }
    }' > ${CTRLM_CONFIG_OEM_ADD}
}
