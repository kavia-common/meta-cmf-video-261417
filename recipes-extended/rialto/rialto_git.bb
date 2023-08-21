SUMMARY = "Rialto"
LICENSE  = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=327e572d11c37963726ba0b02d30cf2c"

SRC_URI = "${CMF_GITHUB_ROOT}/rialto;protocol=${CMF_GIT_PROTOCOL};branch=${CMF_GIT_UPDATE_BRANCH}"
SRC_URI += "file://rialto-compilation-fix.patch;apply=no"
# 9 Aug 2023 or head
SRCREV = "${@bb.utils.contains('DISTRO_FEATURES', 'rialto_head', '${AUTOREV}', '4bf6724bacc38ef380e90cddf143fc5ca7e689d4', d)}"

DEPENDS = "protobuf protobuf-native"

S = "${WORKDIR}/git"
inherit cmake coverity

PACKAGES =+ "${PN}-client ${PN}-server ${PN}-servermanager-lib ${PN}-servermanager-sim"
PROVIDES += "${PN}-client ${PN}-server ${PN}-servermanager-lib ${PN}-servermanager-sim"

PACKAGECONFIG[server] = "-DENABLE_SERVER=ON,-DENABLE_SERVER=OFF,wpeframework-clientlibraries gstreamer1.0 gstreamer1.0-plugins-base glib-2.0 rdk-gstreamer-utils,"
PACKAGECONFIG[servermanager-sim] = "-DENABLE_SERVER_MANAGER=ON,-DENABLE_SERVER_MANAGER=OFF,mongoose,"

# Enable these by default. Package servermanager-lib also needs them.
PACKAGECONFIG ??= "server servermanager-sim"

FILES_${PN}-client += "${libdir}/libRialtoClient.so.*"
FILES_${PN}-server += "${bindir}/RialtoServer"
RDEPENDS_${PN}-server += "rdk-gstreamer-utils"
FILES_${PN}-servermanager-sim += "${bindir}/RialtoServerManagerSim"
FILES_${PN}-servermanager-lib += "${libdir}/libRialtoServerManager.so.*"
RDEPENDS_${PN}-servermanager-lib += "${PN}-server"

# Enable the correct logging compile flag for the image build
# Debug will include all logging, Release includes only fatal, error, warning and milestones
EXTRA_OECMAKE += "${@bb.utils.contains("IMAGE_FEATURES", "prod", "-DRIALTO_BUILD_TYPE=Release", "-DRIALTO_BUILD_TYPE=Debug", d)}"

FILESEXTRAPATHS_prepend := "${THISDIR}/files:"
SRC_URI += "file://rialto-servermanager-sim.service"
SRC_URI += "file://rialto.default-env"
SRC_URI_append_rpi = " file://0001-no-vp9-on-rpi.patch;apply=no"
# we need to patch to code for rialto
do_rialto_rpi_patches() {
    cd ${S}
    if [ -e ${WORKDIR}/0001-no-vp9-on-rpi.patch ]; then
        if [ ! -e rpi_patch_applied ]; then
            bbnote "Patching 0001-no-vp9-on-rpi.patch"
            patch -p1 < ${WORKDIR}/0001-no-vp9-on-rpi.patch
            touch rpi_patch_applied
        fi
    fi
}

addtask rialto_rpi_patches after do_unpack before do_configure

do_rialto_patches() {
    cd ${S}
    if [ -e ${WORKDIR}/rialto-compilation-fix.patch ]; then
        if [ ! -e patch_applied ]; then
            bbnote "Patching rialto-compilation-fix.patch"
            patch -p1 < ${WORKDIR}/rialto-compilation-fix.patch
            touch patch_applied
        fi
    fi
}
addtask rialto_patches after do_unpack before do_configure

inherit systemd
SYSTEMD_PACKAGES = '${@bb.utils.contains("PACKAGECONFIG", "servermanager-sim", "${PN}-servermanager-sim", "", d)}'
SYSTEMD_SERVICE_${PN}-servermanager-sim = "rialto-servermanager-sim.service"

do_install_append() {
    if ${@bb.utils.contains('PACKAGECONFIG', 'servermanager-sim', 'true', 'false', d)}; then

        # Install rialto server manager systemd service file
        install -p -m 0644 -D ${WORKDIR}/rialto-servermanager-sim.service ${D}${systemd_unitdir}/system/rialto-servermanager-sim.service

        # Install rialto configuration file
        install -p -m 0644 -D ${WORKDIR}/rialto.default-env ${D}${sysconfdir}/default/rialto
    fi
}

do_install_append_brcm() {
    if [ -f ${D}${systemd_unitdir}/system/rialto-servermanager-sim.service ];then
        sed -i '/\[Unit\]/a After=nxserver.service' ${D}${systemd_unitdir}/system/rialto-servermanager-sim.service
    fi
}

FILES_${PN}-servermanager-sim += '${@bb.utils.contains("PACKAGECONFIG", "servermanager-sim", "${systemd_unitdir}/system/rialto-servermanager-sim.service", "", d)}'
FILES_${PN}-servermanager-sim += '${@bb.utils.contains("PACKAGECONFIG", "servermanager-sim", "${sysconfdir}/default/rialto", "", d)}'

