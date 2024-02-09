
FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI_remove += " file://0002-Fixing-connection-failure-due-to-CVE-2020-0556.patch"
SRC_URI += " file://0001-RDK-fix-issue-in-bluez5.54-1-1.patch"

