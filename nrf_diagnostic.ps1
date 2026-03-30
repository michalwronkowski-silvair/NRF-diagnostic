Write-Host "=== nRF BLE Sniffer Diagnostic ===`n"

# ===== CONFIG =====
$nrfutil = "$HOME\Downloads\nrfutil.exe"
$pcapFile = "$HOME\Downloads\ble_test.pcap"
$extcapDir = "$env:APPDATA\Wireshark\extcap"
$extcapShim = Join-Path $extcapDir "nrfutil-ble-sniffer-shim.exe"

# ===== HELPERS =====
function Section($t) { Write-Host "`n=== $t ===" }
function OK($t) { Write-Host "OK: $t" }
function FAIL($t) { Write-Host "FAIL: $t" }
function WARN($t) { Write-Host "WARN: $t" }

# ===== STEP 1: nrfutil =====
Section "Check nrfutil"
if (!(Test-Path $nrfutil)) {
    FAIL "nrfutil not found at $nrfutil"
    Write-Host "Put nrfutil.exe in Downloads or edit the script path."
    exit 1
}
OK "nrfutil found"

# ===== STEP 2: list commands =====
Section "Check nrfutil commands"
$commandList = & $nrfutil list 2>&1
$commandList | Out-Host

if (($commandList | Out-String) -notmatch "ble-sniffer") {
    FAIL "ble-sniffer command is not installed"
} else {
    OK "ble-sniffer command is installed"
}

if (($commandList | Out-String) -notmatch "device") {
    FAIL "device command is not installed"
} else {
    OK "device command is installed"
}

# ===== STEP 3: device list =====
Section "Detect device"
$devices = & $nrfutil device list 2>&1
$devices | Out-Host

if (($devices | Out-String) -notmatch "PCA10040") {
    FAIL "nRF52 DK NOT detected"
    exit 1
}
OK "nRF52 DK detected"

$serialMatch = [regex]::Match(($devices | Out-String), '^\s*(\d{6,})', [System.Text.RegularExpressions.RegexOptions]::Multiline)
if ($serialMatch.Success) {
    $serialNumber = $serialMatch.Groups[1].Value
    OK "Detected serial number: $serialNumber"
} else {
    WARN "Could not detect serial number"
}

$portMatch = [regex]::Match(($devices | Out-String), 'COM\d+')
if (-not $portMatch.Success) {
    FAIL "No COM port found"
    exit 1
}
$comPort = $portMatch.Value
OK "Using port $comPort"

# ===== STEP 4: serial ports =====
Section "List Windows serial ports"
try {
    Get-CimInstance Win32_SerialPort | Select-Object DeviceID, Description | Format-Table -AutoSize
} catch {
    WARN "Could not read Windows serial ports"
}

# ===== STEP 5: extcap =====
Section "Check Wireshark extcap"
if (Test-Path $extcapDir) {
    OK "Wireshark extcap directory exists: $extcapDir"
    Get-ChildItem $extcapDir | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize
} else {
    FAIL "Wireshark extcap directory missing: $extcapDir"
}

if (Test-Path $extcapShim) {
    OK "Extcap shim exists"
    Write-Host "Testing extcap shim..."
    & $extcapShim --extcap-interfaces 2>&1 | Out-Host
} else {
    FAIL "Extcap shim not found"
    Write-Host 'Run: & "$HOME\Downloads\nrfutil.exe" ble-sniffer bootstrap'
}

# ===== STEP 6: prepare pcap =====
Section "Prepare PCAP"
if (Test-Path $pcapFile) {
    Remove-Item $pcapFile -Force
    OK "Old PCAP removed"
} else {
    OK "No old PCAP found"
}

# ===== STEP 7: sniff test =====
Section "Sniff test (10 seconds)"
Write-Host "Starting sniff on $comPort ..."
Write-Host "Keep BLE traffic nearby (for example a phone with Bluetooth enabled)."

$proc = Start-Process -FilePath $nrfutil `
    -ArgumentList "ble-sniffer sniff --port $comPort --output-pcap-file `"$pcapFile`" --only-advertising" `
    -NoNewWindow `
    -PassThru

Start-Sleep -Seconds 10

try {
    Stop-Process -Id $proc.Id -Force
    OK "Sniffer stopped after 10 seconds"
} catch {
    WARN "Sniffer process already exited"
}

# ===== STEP 8: validate pcap =====
Section "Validate PCAP"
if (Test-Path $pcapFile) {
    $size = (Get-Item $pcapFile).Length
    OK "PCAP created: $pcapFile"
    OK "PCAP size: $size bytes"

    if ($size -le 24) {
        FAIL "PCAP contains no real BLE data"
        Write-Host "Possible causes:"
        Write-Host "- wrong sniffer firmware"
        Write-Host "- no BLE advertising nearby"
        Write-Host "- sniffer started but radio data did not arrive"
        Write-Host "- UART opened but capture path is not working"
    } elseif ($size -lt 200) {
        WARN "PCAP is very small; only a few packets may have been captured"
    } else {
        OK "Sniffer captured BLE data"
    }
} else {
    FAIL "PCAP file was not created"
}

# ===== STEP 9: final diagnosis =====
Section "Final diagnosis"

$extcapExists = Test-Path $extcapShim
$pcapExists = Test-Path $pcapFile
$pcapSize = 0
if ($pcapExists) {
    $pcapSize = (Get-Item $pcapFile).Length
}

if (-not $extcapExists) {
    FAIL "Wireshark integration is missing"
}

if ($pcapExists -and $pcapSize -gt 24) {
    OK "Board and sniffer appear to work"
    if ($extcapExists) {
        WARN "If Wireshark still does not show the board, the likely issue is Wireshark/extcap integration"
    }
} elseif ($pcapExists -and $pcapSize -le 24) {
    FAIL "Board is detected, but sniffer is not capturing useful BLE traffic"
} else {
    FAIL "Sniffer test failed completely"
}

Write-Host "`n=== End of diagnostic ==="
