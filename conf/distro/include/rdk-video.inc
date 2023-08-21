# Enabling distro related to containerization from a generic layer as this is a default security feature for all platforms
DISTRO_FEATURES_append = " DOBBY_CONTAINERS"
DISTRO_FEATURES_append = " DAC-sec"
DISTRO_FEATURES_remove_ipclient = "DAC-sec"

# Youtube 2024 migration
PREFERRED_VERSION_libcobalt ?= "24.lts.stable"
DISTRO_FEATURES_append = " cobalt-24"

#Enabling distro related to apparmor from a generic layer as this is a default security feature for all platforms
DISTRO_FEATURES_append = " apparmor"

#Ripple 2.0 support for firebolt API support RDKVREL-5
DISTRO_FEATURES_append = " ripple2.0"

# Device Automation Bus support for YT24
DISTRO_FEATURES_append = " enable-dab"
