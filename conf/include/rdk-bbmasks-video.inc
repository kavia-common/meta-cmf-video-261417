BBMASK .= "|meta-rdk-restricted/recipes-raspberrypi/"
BBMASK .= "|meta-rdk-ext/recipes-extended/collectd/collectd_%.bbappend"

# The active rialto recipes are in meta-cmf-video. Masking the ones in meta-rdk-video
BBMASK .= "|meta-rdk-video/recipes-extended/rialto/"

