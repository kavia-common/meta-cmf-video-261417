FILESEXTRAPATHS_prepend := "${THISDIR}/wpeframework:"

SRC_URI_remove = "git://github.com/rdkcentral/ThunderInterfaces.git;protocol=git;branch=R2;name=wpeframework-interfaces"
SRC_URI += "git://github.com/rdkcentral/ThunderInterfaces.git;protocol=https;branch=R2;name=wpeframework-interfaces"
SRC_URI += "file://0001-Support-all-the-resolutions-DeviceInfo.patch"

