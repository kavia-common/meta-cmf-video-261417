LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

DEPENDS += " openssl"
DEPENDS += " alsa-lib"
DEPENDS += " libssh2"
RDEPENDS_${PN} = " mosquitto"

SRC_URI_append = " file://dab-adapter.service "
SRC_URI_append = " file://dab-adapter.path "

FILES_${PN} += "${systemd_unitdir}/system/dab-adapter.service"
FILES_${PN} += "${systemd_unitdir}/system/dab-adapter.path"

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE_${PN} = "dab-adapter.service"

SRC_URI_append = " file://mosquitto.conf "
FILES_${PN} += "${sysconfdir}/mosquitto/mosquitto.conf"

do_install_append() {
  install -d ${D}/${systemd_unitdir}/system
  install -m 0644 ${WORKDIR}/dab-adapter.service ${D}/${systemd_unitdir}/system
  install -m 0644 ${WORKDIR}/dab-adapter.path ${D}/${systemd_unitdir}/system
  install -d ${D}/${sysconfdir}/mosquitto
  install -m 0644 ${WORKDIR}/mosquitto.conf ${D}/${sysconfdir}/mosquitto
}
