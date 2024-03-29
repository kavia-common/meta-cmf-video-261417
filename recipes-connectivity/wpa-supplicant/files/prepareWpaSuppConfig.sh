#!/bin/sh
# If not stated otherwise in this file or this component's Licenses.txt file the
# following copyright and licenses apply:
#
# Copyright 2018 RDK Management
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

. /etc/device.properties
DEBUGINIFILE=""
LOG_LEVEL_STR=""
WPA_SUPP_PID_FILE="/var/run/wpa_supplicant/wlan0.pid"
WPA_SUPP_CONF_DIR="/opt/secure/wifi"
WPA_SUPP_CONF_FILE=$WPA_SUPP_CONF_DIR/wpa_supplicant.conf
WPA_SUPP_ARGS=""
# Protected Management Frames - 0-Disabled, 1-Optional, 2-Required
PMF_CONFIG=1

THIS_SCRIPT=`basename "$0"`

log ()
{
    echo "`date '+%Y %b %d %H:%M:%S.%6N'` [$THIS_SCRIPT]: $*" >> /opt/logs/netsrvmgr.log
}

if [ ! -d $WPA_SUPP_CONF_DIR ]; then
    log "WIFI DIRECTORY NOT THERE!"
fi
while ! mkdir -p "$WPA_SUPP_CONF_DIR" &> /dev/null;do
    log "Unable to create dir $WPA_SUPP_CONF_DIR"
    sleep 3
done

# Generate wpa_supplicant.conf
# 1. If file is not present create one and fill it with ctrl_interface & update_config values
# 2. If file is present and ctrl_interface or update_config values are not present recreate files with proper values
# 3. If file is present and values are proper do Nothing, Use the same

if [ -f $WPA_SUPP_CONF_FILE ]; then
    if [ ! -d /opt/secure ]; then
        log "/opt/secure directory not found"
    elif [ ! -f /opt/secure/wifi/wpa_supplicant.conf ]; then
        log "/opt/secure/wifi/wpa_supplicant.conf file not found"
    elif ! cmp "$WPA_SUPP_CONF_FILE" /opt/secure/wifi/wpa_supplicant.conf; then
        log "$WPA_SUPP_CONF_FILE /opt/secure/wifi/wpa_supplicant.conf files are not similar"
    fi
    if [[ `grep "ctrl_interface=/var/run/wpa_supplicant" $WPA_SUPP_CONF_FILE` ]] && [[ `grep "update_config=1" $WPA_SUPP_CONF_FILE` ]] && [[ `grep "wowlan_triggers=disconnect magic_pkt gtk_rekey_failure" $WPA_SUPP_CONF_FILE` ]]; then
        log "$WPA_SUPP_CONF_FILE file exists and configurations are present"
        sed -i "/bssid=/d" $WPA_SUPP_CONF_FILE
        sed -i "s/key_mgmt=OPEN/key_mgmt=NONE/g" $WPA_SUPP_CONF_FILE
    else
        log "$WPA_SUPP_CONF_FILE file exists, Updating missing configurations..."
        echo "ctrl_interface=/var/run/wpa_supplicant" > $WPA_SUPP_CONF_FILE
        echo "update_config=1" >> $WPA_SUPP_CONF_FILE
	echo "wowlan_triggers=disconnect magic_pkt gtk_rekey_failure" >> $WPA_SUPP_CONF_FILE
    fi
    # Enable 802.11w on wpa_supplicant
    if [[ `grep "pmf=" $WPA_SUPP_CONF_FILE` ]]; then
        echo "PMF is already set in config file"
    else
        echo "pmf=$PMF_CONFIG" >> $WPA_SUPP_CONF_FILE
        echo "PMF is enabled and set to mode "optional"."
    fi
    #Update key_mgmt in wpa_supplicant.conf
    if grep -q 'psk="' $WPA_SUPP_CONF_FILE; then      # conf has passphrase
        sed -i 's/key_mgmt=[ \t]*\(WPA-PSK\|SAE\|WPA-PSK[ \t]*SAE\)[ \t]*$/key_mgmt=WPA-PSK WPA-PSK-SHA256 SAE/g' $WPA_SUPP_CONF_FILE
    elif grep -q 'psk=[^"]' $WPA_SUPP_CONF_FILE; then # conf has psk
        sed -i 's/key_mgmt=[ \t]*WPA-PSK[ \t]*$/key_mgmt=WPA-PSK WPA-PSK-SHA256/g' $WPA_SUPP_CONF_FILE
    fi
    grep -q "key_mgmt=NONE" $WPA_SUPP_CONF_FILE || sed -i "/auth_alg/d" $WPA_SUPP_CONF_FILE
else
    log "$WPA_SUPP_CONF_FILE file is missing. Creating file and updating configurations..."
    echo "ctrl_interface=/var/run/wpa_supplicant" > $WPA_SUPP_CONF_FILE
    echo "update_config=1" >> $WPA_SUPP_CONF_FILE
    echo "wowlan_triggers=disconnect magic_pkt gtk_rekey_failure" >> $WPA_SUPP_CONF_FILE                                                  
    echo "pmf=$PMF_CONFIG" >> $WPA_SUPP_CONF_FILE
fi

# Configuring wpa_supplicant log levels
# Get debug.ini file with opt-override support
if [ -f /opt/debug.ini ]  && [ "$BUILD_TYPE" != "prod" ]; then
   DEBUGINIFILE=/opt/debug.ini
else
   DEBUGINIFILE=/etc/debug.ini
fi

#Read debug.ini file and map to wpa-supplicant logging level
log_line=`grep "LOG.RDK.WIFIWPA" $DEBUGINIFILE`
if [[ "$log_line" =~ "TRACE9" ]]; then
    LOG_LEVEL_STR="-ddd"
elif [[ "$log_line" =~ "TRACE" ]]; then
    LOG_LEVEL_STR="-dd"
elif [[ "$log_line" =~ "DEBUG" ]]; then
    LOG_LEVEL_STR="-d"
elif [[ "$log_line" =~ "INFO" ]]; then
    LOG_LEVEL_STR=""
elif [[ "$log_line" =~ "WARNING" ]]; then
    LOG_LEVEL_STR="-q"
elif [[ "$log_line" =~ "ERROR" ]]; then
    LOG_LEVEL_STR="-qq"
fi

/bin/systemctl set-environment WPA_SUPP_CONF_FILE=$WPA_SUPP_CONF_FILE
/bin/systemctl set-environment WPA_SUPP_ARGS=" -Dnl80211 -c $WPA_SUPP_CONF_FILE -i $WIFI_INTERFACE -P $WPA_SUPP_PID_FILE -t -U $LOG_LEVEL_STR"
