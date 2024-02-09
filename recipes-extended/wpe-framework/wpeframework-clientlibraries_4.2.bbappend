FILESEXTRAPATHS_prepend := "${THISDIR}/wpeframework:"
SRC_URI_remove = "git://github.com/rdkcentral/ThunderClientLibraries.git;protocol=git;branch=R4;name=wpeframework-clientlibraries"
SRC_URI += "git://github.com/rdkcentral/ThunderClientLibraries.git;protocol=https;branch=R4;name=wpeframework-clientlibraries"

#To fix compilation error while building cryptography test apps
SRC_URI += "file://cryptography_test_apps_compilation_fix-R4.patch"
SRC_URI += "file://wpe-cli-AddRefAPI-changes.patch"

EXTRA_OECMAKE += " -DUSE_PROVISIONING=OFF "
