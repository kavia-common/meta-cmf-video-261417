FILESEXTRAPATHS_append := "${THISDIR}/files/:"
SRC_URI_append = " file://0001-HLS-content-is-not-playing-with-Webkitbrowser.patch;patchdir=../"
SRC_URI_append = " file://0002-Enable-webaudio.patch;patchdir=../"
SRC_URI_append = " file://webkit-crash-changes.patch;patchdir=../"
