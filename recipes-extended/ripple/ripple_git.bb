SUMMARY = "Firebolt reference implementation for RDK"
HOMEPAGE = "https://github.com/rdkcentral/Ripple"
SECTION = "console/utils"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=175792518e4ac015ab6696d16c4f607e"

require ripple-versions.inc

SRC_URI += "${OPEN_RIPPLE_SRCURI}"
SRCREV_rmain = "${OPEN_RIPPLE_SRCVER}"

SRC_URI += " \
    file://ripple.conf \
    file://ripple.path \
    "

#NOTE: remove below patches on next version update
SRC_URI += "file://0001-fix-rdk6.1_release_issues.patch"

SRCREV_FORMAT ="rmain"
PV = "${RIPPLE_VERSION}"

#Working directory for open components
S = "${OPEN_RIPPLE_S}"

#Announce as firebolt provider
PROVIDES = "firebolt"
RPROVIDES_${PN} = "firebolt"

#Runtime dependency on wpeframework
RDEPENDS_${PN} = "wpeframework"

#RDK logging support
inherit syslog-ng-config-gen

SYSLOG-NG_FILTER = "ripple"
SYSLOG-NG_SERVICE_ripple = "ripple.service"
# Logs to /opt/logs/ripple.log
SYSLOG-NG_DESTINATION_ripple = "ripple.log"
SYSLOG-NG_LOGRATE_ripple = "high"

CARGO_BUILD_FLAGS += " --features 'sysd'"

#Cargo default to install binaries and libraries. Just install systemd services
do_install_append() {
	install -d ${D}${systemd_unitdir}/system
	install -m 0644 ${OPEN_RIPPLE_S}/systemd/ripple.service ${D}${systemd_unitdir}/system/ripple.service
    install -d ${D}${sysconfdir}
    install -m 0644 ${OPEN_RIPPLE_S}/examples/reference-manifest/IpStb/firebolt-device-manifest.json ${D}${sysconfdir}/firebolt-device-manifest.json
    install -m 0644 ${OPEN_RIPPLE_S}/examples/reference-manifest/IpStb/firebolt-extn-manifest.json ${D}${sysconfdir}/firebolt-extn-manifest.json
    install -m 0644 ${OPEN_RIPPLE_S}/examples/reference-manifest/IpStb/firebolt-app-library.json ${D}${sysconfdir}/firebolt-app-library.json
    install -d ${D}${systemd_unitdir}/system/ripple.service.d/
    install -m 0644 ${S}/../ripple.conf ${D}${systemd_unitdir}/system/ripple.service.d/
    install -m 0644 ${S}/../ripple.path ${D}${systemd_unitdir}/system/ripple.path
}

FILES_${PN} += "${bindir}/*"
FILES_${PN} += "${libdir}/*"
FILES_${PN} += "${systemd_unitdir}/system/*"
FILES_${PN} += "${sysconfdir}/*"
SYSTEMD_SERVICE_${PN} = "ripple.path"

