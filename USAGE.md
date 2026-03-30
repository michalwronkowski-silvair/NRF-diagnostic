# Usage

## Run the diagnostic

Open PowerShell and go to the `scripts` directory:

```powershell
cd .\scripts
.\nrf_diagnostic.ps1
```

## What the script does

1. Checks whether `nrfutil.exe` exists in the user's Downloads folder.
2. Runs `nrfutil list`.
3. Runs `nrfutil device list`.
4. Detects the current COM port automatically.
5. Checks whether the Wireshark extcap shim exists.
6. Runs a 10-second advertising-only BLE capture.
7. Verifies whether a PCAP file was created and whether it contains meaningful data.

## Recommended preparation

Before running the script:

- connect the nRF52 DK by USB
- make sure the board is visible in `nrfutil device list`
- keep a BLE device nearby, such as a phone with Bluetooth enabled
- if possible, trigger advertising activity while the test runs

## Interpreting results

### `PCAP not created`
The sniffer command failed to initialize or did not start properly.

### `PCAP created` with `24 bytes`
The file exists, but only the PCAP header was written. No useful BLE packets were captured.

### `Sniffer captured BLE data`
The board, firmware, port, and sniffing path are probably working.

### `extcap missing`
Wireshark integration is not installed. Run:

```powershell
& "$HOME\Downloads\nrfutil.exe" ble-sniffer bootstrap
```

## Limitations

This script focuses on practical Windows diagnostics. It does not:
- verify RF quality
- verify antenna placement
- decode captured BLE traffic
- repair broken Wireshark installations automatically
