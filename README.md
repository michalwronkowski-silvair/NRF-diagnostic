# nRF BLE Sniffer Diagnostics

A small diagnostic toolkit for validating a Nordic **nRF52 DK (PCA10040 / nRF52832)** setup used with **nRF Util BLE Sniffer** and **Wireshark** on Windows.

## Purpose

This repository helps answer a simple question:

> Is the board working correctly, or is the problem caused by the Wireshark/extcap integration?

It is meant for developers who:
- use an **nRF52832-DK / nRF52 DK**
- flashed Nordic BLE sniffer firmware
- installed `nrfutil`
- cannot see the board in Wireshark
- want a repeatable diagnostic script and a clear troubleshooting flow

## What it checks

The PowerShell diagnostic script verifies:

- `nrfutil.exe` is present
- the `device` and `ble-sniffer` commands are installed
- the board is detected as **PCA10040**
- the current COM port is extracted automatically
- Wireshark `extcap` shim exists
- a short BLE sniff test can create a `.pcap` file
- the `.pcap` file contains real data rather than only a header

## Intended use

Use this repo when:
- Wireshark does not list the Nordic sniffer interface
- `ble-sniffer bootstrap` has already been run
- you want a clean, script-based diagnosis before changing drivers, reinstalling Wireshark, or replacing hardware

## Quick start

1. Put `nrfutil.exe` in your **Downloads** folder.
2. Flash the official Nordic sniffer firmware for **nRF52 DK / nRF52832**.
3. Open **PowerShell**.
4. Run:

```powershell
cd .\scripts
.\nrf_diagnostic.ps1
```

## Typical outcomes

### 1. Board detected, PCAP contains data
The sniffer likely works, and the remaining problem is usually **Wireshark/extcap integration**.

### 2. Board detected, PCAP created but only 24 bytes
The board is visible, but the sniffer is not capturing useful BLE traffic. Common reasons:
- wrong firmware
- no BLE advertising nearby
- sniffer initialization issue
- UART/radio data path problem

### 3. Board not detected
This is usually a cable, driver, USB, or board enumeration issue.

## Repository contents

- `scripts/nrf_diagnostic.ps1` — main diagnostic script
- `docs/USAGE.md` — usage notes and interpretation guide
- `README.md` — project overview
- `LICENSE` — MIT license
- `.gitignore` — basic ignore rules

## Requirements

- Windows PowerShell
- Nordic `nrfutil`
- `nrfutil device` command installed
- `nrfutil ble-sniffer` command installed
- nRF52 DK (PCA10040 / nRF52832)
- Wireshark (optional for the diagnostic script itself, useful for extcap checks)

## Notes

This toolkit is intentionally conservative:
- it does **not** auto-flash firmware by default
- it does **not** modify driver settings
- it does **not** install software for you

Its job is to produce a reliable, repeatable diagnosis.

## License

MIT
