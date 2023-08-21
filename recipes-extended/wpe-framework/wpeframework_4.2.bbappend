require thunder42-override.inc
FILESEXTRAPATHS_prepend := "${THISDIR}/${PN}:"

# the default t4h remote.
SRC_URI += "file://rdkshell_keymapping.json"
EXTRA_OECMAKE += " -DUMASK=001 "

#Added for compilation error for undefined referrence
LDFLAGS += "-lsystemd -lpthread"

do_install_append() {
    install -D -m 0644 ${WORKDIR}/rdkshell_keymapping.json  ${D}${sysconfdir}
}

FILES_${PN} += "${sysconfdir}/rdkshell_keymapping.json"
