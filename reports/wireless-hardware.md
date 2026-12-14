# wireless hardware identification

this report compares the live plum wireless stack with the model information in public device documentation. observations were collected on 14 december 2026. no radio firmware, calibration, or network settings were changed.

## live observations

the live device tree exposes a Wi-Fi node with:

`compatible = "amlogic, aml_wifi"`

the SDIO controller is identified as:

`amlogic,meson-mmc-axg`

seven SDIO functions were present. each reported:

| field | value |
| --- | --- |
| vendor | `0x8888` |
| device | `0x8888` |
| class | `0x07` |
| bound driver | `aml_w1_sdio` |

the loaded module set included `aml_sdio`, `vlsicomm`, and `sdio_bt`. the vendor driver binary exports symbols containing `aml_w1_sdio` and `aml_w1_bt`.

## bluetooth side

the stock startup script `/etc/init.d/S50hci0` calls `yandex-wifichipmodel`. on this unit it returns `Amlogic`, which selects the Amlogic Bluetooth attach branch:

- loads `sdio_bt`;
- uses `hciattach` on `/dev/ttyS1`;
- selects the `aml` protocol;
- waits for `hci0`.

the firmware directory `/etc/bluetooth/w1` contains `w1_bt_fw_uart.bin` and its fallback image. the same directory contains `aml_bt_rf.txt`.

these observations show a shared Amlogic W1-style Wi-Fi / Bluetooth support stack: Wi-Fi uses SDIO and Bluetooth is attached through a UART path after the SDIO Bluetooth support is loaded.

## comparison with hackalice.me

the [Plum device page](https://hackalice.me/devices/station-lite2/) describes a Unisoc combo radio. the generic [network page](https://hackalice.me/internals/network/) also discusses Unisoc UWE5621, but that page explicitly says it was captured from the first-generation Lite, not this Plum unit.

the live Plum device tree, SDIO IDs, loaded drivers, helper output, init script, and W1 firmware filenames do not match the Unisoc driver naming shown in that documentation. this may reflect a different hardware revision or an outdated / generalized radio description.

## likely chip family

public third-party driver documentation describes Amlogic W155S1 / W155S2 devices using SDIO ID `0x8888:0x8888`, the `aml_w1_sdio` driver family, and a Bluetooth companion path using `sdio_bt` plus a UART firmware download.

the observed Plum stack is a strong match for the Amlogic W1 family. W155S1 / W155S2 is therefore a plausible identification, but the live device tree does not contain an explicit W155S1 or W155S2 part number. the exact silicon variant and module vendor remain unconfirmed.

## what is confirmed and what is not

| statement | status |
| --- | --- |
| Wi-Fi device tree compatible is Amlogic `aml_wifi` | confirmed locally |
| SDIO ID is `0x8888:0x8888` | confirmed locally |
| bound SDIO driver is `aml_w1_sdio` | confirmed locally |
| Bluetooth uses the Amlogic attach branch on `ttyS1` | confirmed locally |
| W1 Bluetooth firmware files are present | confirmed locally |
| radio is from the Amlogic W1 family | strongly supported |
| exact chip is W155S1 or W155S2 | not confirmed |
| module manufacturer and model | not confirmed |
| radio differs from the Unisoc description on hackalice.me | local evidence conflicts with that description |

## references

- [Plum device profile](https://hackalice.me/devices/station-lite2/)
- [network and ports reference](https://hackalice.me/internals/network/)
- [Amlogic W155S1 Wi-Fi driver notes](https://githubhelp.com/thanhnhu/wifi-amlogic-w1)
- [Amlogic W155S1 Bluetooth driver notes](https://githubhelp.com/thanhnhu/aml_bt)

## next evidence needed

an explicit module label, a model-specific device-tree compatible, or a trusted board schematic / bill of materials would be needed to distinguish W155S1 from W155S2 and identify the module vendor. no such identifier was found in the inspected live tree.
