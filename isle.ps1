# SeaOS-u virtual masinda ise salir ve ekran sekli cekir.
# Istifade:
#   powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Yaz "komek|saat"
#   powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Pencere -Qalsin
param(
    [int]$Saniye = 7,         # boot ucun gozleme
    [int]$Gozle = 2500,       # her emrden sonra gozleme (ms)
    [string]$Yaz = "",        # VM-e yazilacaq emrler, "|" ile ayrilir (her birinden sonra Enter)
    [string]$Sekil = "",      # ekran seklinin yolu
    [switch]$Qalsin,          # VM isleyib qalsin
    [switch]$Pencere          # pencere ile ac (headless deyil)
)

$ErrorActionPreference = "Continue"
$vb = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$ad = "SeaOS"
$kok = Split-Path -Parent $MyInvocation.MyCommand.Path
$img = Join-Path $kok "seaos.img"
$vdi = Join-Path $kok "seaos.vdi"
if ($Sekil -eq "") { $Sekil = Join-Path $kok "ekran.png" }

if (-not (Test-Path $img)) { throw "seaos.img yoxdur - evvelce: SEA_CILPAQ=1 ./sea-vm.exe seaos/qur.sea" }

# ASCII -> skan kodu (set 1). keyboardputstring etibarsizdir, xam kodlar isledilir.
$kod = @{
    'a'=0x1E;'b'=0x30;'c'=0x2E;'d'=0x20;'e'=0x12;'f'=0x21;'g'=0x22;'h'=0x23;'i'=0x17;'j'=0x24
    'k'=0x25;'l'=0x26;'m'=0x32;'n'=0x31;'o'=0x18;'p'=0x19;'q'=0x10;'r'=0x13;'s'=0x1F;'t'=0x14
    'u'=0x16;'v'=0x2F;'w'=0x11;'x'=0x2D;'y'=0x15;'z'=0x2C
    '1'=0x02;'2'=0x03;'3'=0x04;'4'=0x05;'5'=0x06;'6'=0x07;'7'=0x08;'8'=0x09;'9'=0x0A;'0'=0x0B
    '-'=0x0C;'='=0x0D;'['=0x1A;']'=0x1B;';'=0x27;"'"=0x28;'\'=0x2B
    ','=0x33;'.'=0x34;'/'=0x35;' '=0x39
}
$shiftli = @{ '_'=0x0C;'+'=0x0D;':'=0x27;'"'=0x28;'<'=0x33;'>'=0x34;'?'=0x35;'!'=0x02;'*'=0x09;'('=0x0A;')'=0x0B }

function Get-Skan([string]$metn) {
    $s = @()
    foreach ($c in $metn.ToCharArray()) {
        $ch = [string]$c
        $kicik = $ch.ToLower()
        if ($kod.ContainsKey($kicik)) {
            $k = $kod[$kicik]
            if ($ch -cne $kicik) { $s += "2a"; $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)); $s += "aa" }
            else { $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)) }
        } elseif ($shiftli.ContainsKey($ch)) {
            $k = $shiftli[$ch]
            $s += "2a"; $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)); $s += "aa"
        }
    }
    return $s
}

# --- kohne VM-i sil ---
$varmi = & $vb list vms | Select-String -SimpleMatch "`"$ad`""
if ($varmi) {
    & $vb controlvm $ad poweroff | Out-Null
    Start-Sleep -Milliseconds 700
    & $vb unregistervm $ad --delete | Out-Null
}
if (Test-Path $vdi) {
    & $vb closemedium disk $vdi --delete | Out-Null
    if (Test-Path $vdi) { Remove-Item $vdi -Force }
}

# --- xam obrazi VDI-ye cevir ---
& $vb convertfromraw $img $vdi --format VDI | Out-Null

# --- VM yarat ---
& $vb createvm --name $ad --ostype Other_64 --register | Out-Null
& $vb modifyvm $ad --memory 512 --vram 16 --firmware bios --graphicscontroller vboxvga `
    --audio-driver none --nic1 none --boot1 disk --boot2 none --boot3 none --boot4 none | Out-Null
& $vb storagectl $ad --name "IDE" --add ide | Out-Null
& $vb storageattach $ad --storagectl "IDE" --port 0 --device 0 --type hdd --medium $vdi | Out-Null

# --- ise sal ---
$tip = if ($Pencere) { "gui" } else { "headless" }
& $vb startvm $ad --type $tip | Out-Null
Start-Sleep -Seconds $Saniye

# --- emrleri yaz ---
$emrler = @()
if ($Yaz -ne "") { $emrler = $Yaz -split "\|" }
foreach ($e in $emrler) {
    $s = Get-Skan $e
    if ($s.Count -gt 0) { $null = & $vb controlvm $ad keyboardputscancode @s }
    Start-Sleep -Milliseconds 200
    $null = & $vb controlvm $ad keyboardputscancode 1c 9c
    Start-Sleep -Milliseconds $Gozle
}

& $vb controlvm $ad screenshotpng $Sekil | Out-Null
Write-Output "Ekran sekli: $Sekil"

if (-not $Qalsin) {
    & $vb controlvm $ad poweroff | Out-Null
}
