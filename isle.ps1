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
    [switch]$Pencere,         # pencere ile ac (headless deyil)
    [string]$Fayl = ""        # emrler fayli (UTF-8), her setir bir emr
)
# -Fayl xususi duymeleri: <<enter>> <<tab>> <<bs>> <<up>> <<down>> <<left>> <<right>>
#   <<home>> <<end>> <<del>> <<pgup>> <<pgdn>> <<esc>> <<c-s>> (Ctrl+herf) <<cs>> (Ctrl+Bosluq)
#   <<noenter>> (sonda Enter basilmasin) <<gozle>> (1 saniye) <<sekil:ad>> (ara ekran sekli)
#   Azerbaycan herfleri avtomatik AZ duzenine kecib yazilir.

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
$shiftli = @{ '_'=0x0C;'+'=0x0D;':'=0x27;'"'=0x28;'<'=0x33;'>'=0x34;'?'=0x35;'!'=0x02;'*'=0x09;'('=0x0A;')'=0x0B
    '@'=0x03;'#'=0x04;'$'=0x05;'%'=0x06;'^'=0x07;'&'=0x08;'{'=0x1A;'}'=0x1B;'|'=0x2B;'~'=0x29 }
# AZ duzeninde herfler -> (skan kodu, shift)
$az = New-Object System.Collections.Hashtable ([StringComparer]::Ordinal)
$az[[string][char]0x259] = @(0x28, $false); $az[[string][char]0x18F] = @(0x28, $true)
$az[[string][char]0x131] = @(0x27, $false)
$az[[string][char]0xF6]  = @(0x1A, $false); $az[[string][char]0xD6]  = @(0x1A, $true)
$az[[string][char]0xFC]  = @(0x11, $false); $az[[string][char]0xDC]  = @(0x11, $true)
$az[[string][char]0x15F] = @(0x34, $false); $az[[string][char]0x15E] = @(0x34, $true)
$az[[string][char]0xE7]  = @(0x33, $false); $az[[string][char]0xC7]  = @(0x33, $true)
$az[[string][char]0x11F] = @(0x1B, $false); $az[[string][char]0x11E] = @(0x1B, $true)
$az[[string][char]0x130] = @(0x17, $true)
# AZ duzeninde menasi deyisen ASCII duymeleri
$azToxunur = "w;',./[]WI:`"<>?{}"
$script:duzenAz = $false
$xususi = @{
    'enter'=@('1c','9c'); 'tab'=@('0f','8f'); 'bs'=@('0e','8e'); 'esc'=@('01','81')
    'up'=@('e0','48','e0','c8'); 'down'=@('e0','50','e0','d0'); 'left'=@('e0','4b','e0','cb'); 'right'=@('e0','4d','e0','cd')
    'home'=@('e0','47','e0','c7'); 'end'=@('e0','4f','e0','cf'); 'del'=@('e0','53','e0','d3')
    'pgup'=@('e0','49','e0','c9'); 'pgdn'=@('e0','51','e0','d1')
    'c-tab'=@('1d','0f','8f','9d')
    'win'=@('e0','5b','e0','db')
    'c-up'=@('1d','e0','48','e0','c8','9d')
    'f2'=@('3c','bc')
    'c-left'=@('1d','e0','4b','e0','cb','9d'); 'c-right'=@('1d','e0','4d','e0','cd','9d')
    's-end'=@('2a','e0','4f','e0','cf','aa'); 's-right'=@('2a','e0','4d','e0','cd','aa'); 's-down'=@('2a','e0','50','e0','d0','aa')
}
function Duzen-Deyis { $script:duzenAz = -not $script:duzenAz; return @('1d','39','b9','9d') }

function Get-Skan([string]$metn) {
    $s = @()
    $i = 0
    while ($i -lt $metn.Length) {
        if ($metn.Substring($i).StartsWith("<<")) {
            $son = $metn.IndexOf(">>", $i)
            $t = $metn.Substring($i + 2, $son - $i - 2)
            $i = $son + 2
            if ($xususi.ContainsKey($t)) { $s += $xususi[$t] }
            elseif ($t -eq 'cs') { $s += Duzen-Deyis }
            elseif ($t.StartsWith('c-')) {
                $k = $kod[$t.Substring(2, 1)]
                $s += '1d'; $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)); $s += '9d'
            }
            continue
        }
        $ch = [string]$metn[$i]
        $i++
        if ($az.ContainsKey($ch)) {
            if (-not $script:duzenAz) { $s += Duzen-Deyis }
            $k = $az[$ch][0]
            if ($az[$ch][1]) { $s += "2a"; $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)); $s += "aa" }
            else { $s += ("{0:x2}" -f $k); $s += ("{0:x2}" -f ($k + 0x80)) }
            continue
        }
        if ($script:duzenAz -and $azToxunur.Contains($ch)) { $s += Duzen-Deyis }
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
& $vb modifyvm $ad --memory 1024 --vram 128 --firmware bios --graphicscontroller vboxvga `
    --audio-driver none --nic1 none --boot1 disk --boot2 none --boot3 none --boot4 none | Out-Null
# Ekranin fiziki olcusu (Windows-un 125%/150% boyutmesinden asili olmayaraq).
# SeaOS hemin olcude cekir, VirtualBox tam ekranda 1:1 gosterir: piksel dartilmir.
$en = 1920; $hund = 1080
try {
    $vk = Get-CimInstance Win32_VideoController | Where-Object { $_.CurrentHorizontalResolution } | Select-Object -First 1
    if ($vk) { $en = [int]$vk.CurrentHorizontalResolution; $hund = [int]$vk.CurrentVerticalResolution }
} catch {}
if ($en -gt 1920) { $en = 1920 }
if ($hund -gt 1200) { $hund = 1200 }
& $vb setextradata $ad "CustomVideoMode1" "$($en)x$($hund)x32" | Out-Null
& $vb setextradata $ad "GUI/Scale" "false" | Out-Null
& $vb setextradata $ad "GUI/HiDPI/UnscaledOutput" "true" | Out-Null
& $vb setextradata $ad "GUI/Fullscreen" "true" | Out-Null
& $vb storagectl $ad --name "IDE" --add ide | Out-Null
& $vb storageattach $ad --storagectl "IDE" --port 0 --device 0 --type hdd --medium $vdi | Out-Null

# --- ise sal ---
$tip = if ($Pencere) { "gui" } else { "headless" }
& $vb startvm $ad --type $tip | Out-Null
Start-Sleep -Seconds $Saniye

# --- emrleri yaz ---
$emrler = @()
if ($Yaz -ne "") { $emrler = $Yaz -split "\|" }
if ($Fayl -ne "") { $emrler = Get-Content -Encoding UTF8 $Fayl | Where-Object { $_ -ne "" -and -not $_.StartsWith("//") } }
foreach ($e in $emrler) {
    $enter = $true
    if ($e.Contains("<<noenter>>")) { $enter = $false; $e = $e.Replace("<<noenter>>", "") }
    if ($e.StartsWith("<<sekil:")) {
        $sad = $e.Substring(8, $e.Length - 10)
        & $vb controlvm $ad screenshotpng (Join-Path $kok "$sad.png") | Out-Null
        Write-Output "Ara sekil: $sad.png"
        continue
    }
    if ($e -eq "<<gozle>>") { Start-Sleep -Seconds 1; continue }
    $s = Get-Skan $e
    # VBoxManage bir defede cox kod qebul etmir - hisselerle gonderilir
    for ($j = 0; $j -lt $s.Count; $j += 24) {
        $son = [Math]::Min($j + 24, $s.Count) - 1
        $hisse = $s[$j..$son]
        $null = & $vb controlvm $ad keyboardputscancode @hisse
        Start-Sleep -Milliseconds 60
    }
    Start-Sleep -Milliseconds 200
    if ($enter) { $null = & $vb controlvm $ad keyboardputscancode 1c 9c }
    Start-Sleep -Milliseconds $Gozle
}

& $vb controlvm $ad screenshotpng $Sekil | Out-Null
Write-Output "Ekran sekli: $Sekil"

if (-not $Qalsin) {
    & $vb controlvm $ad poweroff | Out-Null
}
