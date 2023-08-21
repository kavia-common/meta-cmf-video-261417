SUMMARY  = "RDK services LISA plugin"
LICENSE  = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=16cf2209d4e903e4d5dcd75089d7dfe2"
PR = "r1"
PV = "3.0+git${SRCPV}"
S = "${WORKDIR}/git"

inherit cmake pkgconfig

DEPENDS += "wpeframework wpeframework-interfaces boost curl libarchive wpeframework-tools-native"

FILESEXTRAPATHS_prepend := "${THISDIR}/${PN}:"
SRC_URI = "git://github.com/stagingrdkm/LISA.git;branch=main;protocol=https"
SRC_URI += "file://0200-Add-LISA-conf-in.patch;apply=no"
SRC_URI += "file://0100-update-config.patch;apply=no"

do_lisa_patches() {
    cd ${S}
	if [ -e ${WORKDIR}/0200-Add-LISA-conf-in.patch ]; then
        if [ ! -e lisa_patch_0200_applied ]; then
            bbnote "Patching 0200-Add-LISA-conf-in.patch"
            patch -p1 < ${WORKDIR}/0200-Add-LISA-conf-in.patch
            touch lisa_patch_0200_applied
        fi
    fi
	
    if [ -e ${WORKDIR}/0100-update-config.patch ]; then
        if [ ! -e lisa_patch_0100_applied ]; then
            bbnote "Patching 0100-update-config.patch"
            patch -p1 < ${WORKDIR}/0100-update-config.patch
            touch lisa_patch_0100_applied
        fi
    fi
}
addtask lisa_patches after do_unpack before do_configure

SRC_URI += "file://amlogic.cmake;subdir=git"
SRC_URI += "file://raspberrypi.cmake;subdir=git"

TOOLCHAIN = "gcc"
EXTRA_OECMAKE += "-DCMAKE_SYSROOT=${STAGING_DIR_HOST}"
EXTRA_OECMAKE += "-DBUILD_REFERENCE=${SRCREV}"
EXTRA_OECMAKE_brcm += "-DBUILD_BROADCOM=ON"
EXTRA_OECMAKE_rpi += "-DBUILD_RASPBERRYPI=ON"
EXTRA_OECMAKE_amlrefapp += "-DBUILD_AMLOGIC=ON"

# Overwrite SRCREV to fixed stagingrdkm/LISA revision.
SRCREV = "68aff04e2598baf7c0172f6a239672d007d91a89"

OECMAKE_TARGET_COMPILE = "WPEFrameworkLISA"
OECMAKE_TARGET_INSTALL = "LISA/install"

FILES_SOLIBSDEV = ""
FILES_${PN} += "${libdir}/wpeframework/plugins/*.so ${libdir}/*.so ${datadir}/WPEFramework/*"

INSANE_SKIP_${PN} += "libdir staticdev dev-so"
INSANE_SKIP_${PN}-dbg += "libdir"

