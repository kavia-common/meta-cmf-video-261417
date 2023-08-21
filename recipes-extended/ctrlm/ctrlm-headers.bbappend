FILESEXTRAPATHS_prepend := "${THISDIR}/files:"

SRC_URI += "file://RCU-refactor-changes-added.patch;apply=no"
do_ctrlm_patches() {
    cd ${S}
    if [ -e ${WORKDIR}/RCU-refactor-changes-added.patch ]; then
        if [ ! -e ctrlm_patch_applied ]; then
            bbnote "Patching RCU-refactor-changes-added.patch"
            patch -p1 < ${WORKDIR}/RCU-refactor-changes-added.patch
            touch ctrlm_patch_applied
        fi
    fi
}
addtask ctrlm_patches after do_unpack do_patch before do_configure
