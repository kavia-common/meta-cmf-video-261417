# depending on detected platform during build
# set correct dacBundlePlatformNameOverride and
# dacBundleFirmwareCompatibilityKey in LISA.json config
# Also add asmsUrl
 
def get_lisa_dac_config(d):
    machine_config_map = {
        'raspberrypi-': ('rpi3', '1.0.0-f4b0603d7d93dfa10ed932ddb0f324d334bc40f9-dbg'),
        'raspberrypi4': ('rpi4', '1.0.0-e71889dc02521bfdc2f9f38f750b34224184c375-dbg'),
        'brcm972180hbc': ('7218c', '1.0.0-41abf2fba994b2d04baedeca6d5adf097ece9f79-dbg'),
        'brcm972127ott': ('72127ott', ''),
        'ah212': ('ah212', '1.0.0-aaa9510325f054535768497092c973872d44fef3-dbg'),
        'at301': ('ah212', '1.0.0-aaa9510325f054535768497092c973872d44fef3-dbg'),
        'hp44h': ('ah212', '1.0.0-aaa9510325f054535768497092c973872d44fef3-dbg'),
        'ap222': ('ap222', '1.0.0-8d58497b284a33438d8c3a6e727caba1ac6ff5c8-dbg'),
        'mediabox': ('rtd1319', '1.0.0-de43b2c138d739b6fc199deb2282c482935d73af-dbg'),
        'blade': ('rtd1319', '1.0.0-de43b2c138d739b6fc199deb2282c482935d73af-dbg'),
        'm393': ('m393', '1.0.0-133c97e6d586132d7986d4f1d3cbb9e167de04c1-dbg')
    }

    m = d.getVar('MACHINE', True)
    for key in machine_config_map:
        if key in m:
            return machine_config_map[key]
    return '',''

CONFIG_URL ?= "https://280222515084-rdkm-apps-resources.s3.eu-central-1.amazonaws.com/configuration/cpe.json"
LISA_DAC_CONFIG_PLATFORM ?= "${@get_lisa_dac_config(d)[0]}"
LISA_DAC_CONFIG_FIRMWARE ?= "${@get_lisa_dac_config(d)[1]}"

python do_inject_dac_config() {
    import json

    for root, dirs, files in os.walk(d.getVar('D', True)):
        if 'LISA.json' in files:
            file_path = os.path.join(root, 'LISA.json')
            print(f"Found LISA config at: {file_path}")

            with open(file_path, 'r') as f:
                json_data = json.load(f)

            variables_mapping = {
                'LISA_DAC_CONFIG_PLATFORM': 'dacBundlePlatformNameOverride',
                'LISA_DAC_CONFIG_FIRMWARE': 'dacBundleFirmwareCompatibilityKey',
                'CONFIG_URL': 'configUrl'
            }

            for yocto_var, json_key in variables_mapping.items():
                value = d.getVar(yocto_var, True).strip()
                if value:
                    json_data['configuration'][json_key] = value

            with open(file_path, 'w') as f:
                json.dump(json_data, f, indent=2)
}

addtask inject_dac_config after do_install before do_package
