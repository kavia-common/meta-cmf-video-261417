SUMMARY  = "RDK services LISA plugin"
LICENSE  = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
PR = "r1"
PV = "3.0+git${SRCPV}"
S = "${WORKDIR}/git"

inherit cmake pkgconfig coverity

DEPENDS += "wpeframework wpeframework-interfaces boost curl libarchive wpeframework-tools-native"

FILESEXTRAPATHS_prepend := "${THISDIR}/${PN}:"
SRC_URI = "${CMF_GITHUB_ROOT}/LISA;protocol=${CMF_GIT_PROTOCOL};branch=${CMF_GITHUB_MAIN_BRANCH}"
SRC_URI += "file://0100-update-config.patch;apply=no"

do_lisa_patches() {
    cd ${S}
    if [ -e ${WORKDIR}/0100-update-config.patch ]; then
        if [ ! -e lisa_patch_0100_applied ]; then
            bbnote "Patching 0100-update-config.patch"
            patch -p1 < ${WORKDIR}/0100-update-config.patch
            touch lisa_patch_0100_applied
        fi
    fi
}
addtask lisa_patches after do_unpack before do_configure

TOOLCHAIN = "gcc"
EXTRA_OECMAKE += "-DCMAKE_SYSROOT=${STAGING_DIR_HOST}"
EXTRA_OECMAKE += "-DBUILD_REFERENCE=${SRCREV}"

# 18 Dec 2023 or head
SRCREV = "${@bb.utils.contains('DISTRO_FEATURES', 'rdkservice_lisa_head', '${AUTOREV}', 'f0888c8f5a3919540952fb24cc466cfc97d08f07', d)}"

OECMAKE_TARGET_COMPILE = "WPEFrameworkLISA"
OECMAKE_TARGET_INSTALL = "LISA/install"

FILES_SOLIBSDEV = ""
FILES_${PN} += "${libdir}/wpeframework/plugins/*.so ${libdir}/*.so ${datadir}/WPEFramework/*"

INSANE_SKIP_${PN} += "libdir staticdev dev-so"
INSANE_SKIP_${PN}-dbg += "libdir"

include rdkservice-lisa-dac-config.inc
