FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI += "file://prepareWpaSuppConfig.sh"

FILES_${PN} += "/lib/rdk/prepareWpaSuppConfig.sh"


do_install_append() {
        install -d ${D}/lib/rdk/
        install -m 0755 ${WORKDIR}/prepareWpaSuppConfig.sh ${D}/lib/rdk/
}
