FILESEXTRAPATHS_prepend := "${THISDIR}/wpeframework:"

SRC_URI_remove = "git://github.com/rdkcentral/ThunderInterfaces.git;protocol=git;branch=R4;name=wpeframework-interfaces"
SRC_URI += "git://github.com/rdkcentral/ThunderInterfaces.git;protocol=https;branch=R4;name=wpeframework-interfaces"

#Thunder4 TODO(rebased the patches for thunder4.2)
SRC_URI += "file://dtv_outofprocess-R4.patch"
SRC_URI += "file://dtv_rdkdev-677-R4.patch"
SRC_URI += "file://Add_VA_DeviceInfo_R4.2.patch"

