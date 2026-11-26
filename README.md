# SeaOS — Sea dilində yazılmış əməliyyat sistemi

> **Bu repoda yalnız SeaOS-un öz mənbəyi var.** Yığmaq üçün Sea dilinin alətləri
> (`sea-vm.exe`, `seaos/sea-cilpaq.exe`) və mənbəyi (`kompilyator/`, `seavm/`, `yerli/`)
> lazımdır — onlar Sea layihəsinin əsas reposundadır. Bu qovluq orada `seaos/` kimi durur,
> aşağıdakı əmrlər də həmin reponun kökündən işlədilir.
>
> Lisenziya: [LICENSE](LICENSE) (bütün hüquqlar qorunur). Şriftlər — SIL OFL 1.1
> ([sriftler/OFL.txt](sriftler/OFL.txt)).


Boot sektorundan qrafik interfeysə qədər **hər şey Sea dilindədir**. Nə C, nə assembler
(nasm/gas), nə linker, nə də hazır kitabxana: maşın kodunun hər baytını özümüz yazmışıq.
Mətn **öz TrueType mühərrikimizlə** çəkilir (Sea-da yazılıb); şrift faylı — açıq lisenziyalı
Geist və Geist Mono (SIL OFL 1.1, `sriftler/OFL.txt`). Köhnə öz bitmap şriftimiz ehtiyat yol kimi qalır.

```
cekirdek.sea
   ↓  kompilyator/kompilyator.sea      (parser — Sea-da)
   ↓  yerli/x64_kompilyator.sea        (AST → x86-64 maşın kodu — Sea-da)
   ↓  seaos/xam.sea                    (başlıqsız binar — Sea-da)
cekirdek.bin  →  seaos/yukleyici.sea   (boot sektoru + uzun rejim + VESA — Sea-da)
   ↓  seaos/qur.sea                    (disk obrazı — Sea-da)
seaos.img  →  virtual maşın / real kompüter
```

![SeaOS — masaüstü](masaustu.png)

![SeaOS — eyni anda işləyən proseslər](prosesler.png)

![SeaOS — Qeyd redaktoru](redaktor.png)

![SeaOS — Fayllar](fayllar.png)

## İşləyənlər

| Hissə | Vəziyyət |
|---|---|
| **Yükləyici** | BIOS boot sektoru (512 bayt), E820 yaddaş xəritəsi, A20, unreal rejim, çəkirdəyi 1 MB-a yükləmə, 4 GB eyniləşdirilmiş səhifə cədvəli, **uzun rejim (64 bit)**, **VESA** — 1600×900-ə qədər ən böyük 32 bitlik rejim (virtual maşının pəncərəsinə sığır) |
| **Şrift mühərriki** | TrueType: `cmap`, `glyf`, `loca`, `hmtx`, kompozit hərflər, kvadratik əyrilər; hamarlanmış rəstrləşdirmə (4 alt-sətir, dəqiq üfüqi örtük), istənilən ölçü, hərf keşi. Şriftlər disk obrazının 20480-ci sektorundan oxunur |
| **Masaüstü** | Proqram nişanları (loqolar kodla çəkilir), iki kliklə açılır; dokda sancılmış Terminal, Fayllar, Qeyd, Saat |
| **Çəkirdək** | Uzun rejimdə Sea proqramı kimi işləyir: öz yaddaş ayırıcısı, istisnalar, mətnlər, siyahılar, lüğətlər, siniflər |
| **Qrafika** | Xətti kadr buferi: piksel, düzbucaqlı, qradient, çərçivə, blok köçürmə |
| **Şrift** | **Öz şriftimiz** — 8×14 xana, 113 hərf, Azərbaycan hərfləri (ə ı ö ü ş ç ğ İ Ə) daxil |
| **Masaüstü** | Qradientli fon, başlıq zolaqlı pəncərə, kölgə, tapaq (taskbar), "Başlat" düyməsi, canlı saat |
| **Pəncərələr** | 8-ə qədər pəncərə: z-sıra, fokus, siçanla sürükləmə, kiçilt/bağla, tapaqda hər pəncərə üçün düymə, "Başlat" menyusundan yeni pəncərə, bağlanan pəncərənin yeri təkrar işlədilir. Klaviatura **fokusdakı pəncərəyə** gedir. Növlər: qabıq, saat, fayllar, Qeyd, haqqında |
| **Qeyd (redaktor)** | Sətir nömrələri, cari sətrin işıqlandırılması, **Sea sintaksisinin rənglənməsi** (açar sözlər, sətirlər, ədədlər, şərhlər, funksiya çağırışları), avtomatik girinti, ağıllı Home, oxlar/PgUp/PgDn/Delete, siçanla kursor, şaquli və üfüqi sürüşmə. `Ctrl+S` saxlayır, `Ctrl+R` .sea faylını saxlayıb qabıqda işlədir, `Ctrl+W` bağlayır. Mətn Unicode kod nöqtələri kimi saxlanılır, diskə UTF-8 yazılır |
| **Fayllar (fayl meneceri)** | Qovluq və fayl nişanları, ölçülər, seçim; oxlarla gəzmək, `Enter`/iki kliklə açmaq (qovluğa girir, faylı Qeyd-də açır), `Backspace` ilə yuxarı qovluğa |
| **Konsol** | Pəncərənin içində mətn terminalı: sürüşdürmə, rənglər, kursor |
| **Siçan** | PS/2 siçan (sorğu ilə), öz kursor şəkli, fon bərpası |
| **Klaviatura** | PS/2, shift/caps/ctrl, E0 düymələri (oxlar, Home/End, PgUp/PgDn, Delete), kəsmə ilə halqa buferi. **Azərbaycan düzəni** (ə ı ö ü ş ç ğ İ) — `Ctrl+Boşluq` və ya dokdakı EN/AZ düyməsi ilə |
| **Kəsmələr** | IDT (256 giriş), PIC yenidən xəritələnib (IRQ → 32..47), PIT 100 Hz; işləyicilərin maşın kodunu çəkirdək özü yazır; boş vaxtda prosessor `hlt` ilə dayanır |
| **Disk** | ATA PIO (LBA28) oxuma/yazma, IDENTIFY, kəsməsiz rejim (nIEN) |
| **SeaFS** | Öz qovluq sistemimiz: super blok, blok xəritəsi, inode cədvəli, qovluqlar, fayllar |
| **SeaPaket** | Paket anbarı diskdə; `paket siyahı`, `paket yüklə` → `/proqramlar/<ad>/` |
| **Proseslər** | Bir neçə Sea proqramı **eyni anda**, hər biri öz pəncərəsində. Hər prosesin öz VM vəziyyəti (stek, çərçivələr, qloballar) var; planlayıcı növbə ilə kvant verir — VM dövrün geri keçidlərini sayır və kvant bitəndə proqramı təhlükəsiz nöqtədə saxlayır. `gözlə()` və `kadr()` prosesi yuxuya verir, boş vaxtda prosessor `hlt` ilə dayanır. `başlat`, `ps`, `dayandır`; redaktorda `Ctrl+R` |
| **Proqramlar üçün qrafika** | Prosesin pəncərəsi piksel kətanıdır: `fon`, `düzbucaq`, `dairə`, `xətt`, `yazı`, `piksel`, `rgb`, `kadr`; giriş: `klaviş`, `siçan_x`, `siçan_y`, `siçan_basılıb`; ölçü: `ekran_eni`, `ekran_hündürlüyü`. `çap et` kətana terminal kimi yazır. Nümunələr `format`-dan sonra `/nümunələr`-dədir |
| **Sea proqramları** | Sea-nın öz kompilyatoru və virtual maşını çəkirdəyin içindədir: `işlət <fayl.sea>` proqramı SeaOS-un daxilində kompilyasiya edib icra edir |
| **Qabıq** | 30-dan çox əmr, Azərbaycan və latın yazılışı, ↑/↓ ilə əmr tarixçəsi, `Ctrl+L` təmizləmə |
| **Saat** | CMOS real vaxt saatı |

Mətn rejimi (VGA 80×25) ehtiyat yol kimi saxlanılıb: VESA alınmasa, sistem yenə işləyir.

## Yığmaq və işə salmaq

```bash
# bir addımda: çəkirdəyi kompilyasiya edib obraz yığır
SEA_CILPAQ=1 ./sea-vm.exe seaos/qur.sea

# və ya iki addımda (kompilyator mənbəyindən asılı olmadan, daha sürətli)
SEA_CILPAQ=1 ./seaos/sea-cilpaq.exe seaos/cekirdek/cekirdek.sea -o seaos/cekirdek.bin
./sea-vm.exe seaos/qur_bin.sea

# VirtualBox-da işə sal (pəncərə ilə, siçanı sınamaq üçün)
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Pencere -Qalsin

# avtomatik sınaq: əmrləri yazıb ekran şəklini çəkir
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Yaz "format|ls|saat"

# ssenari faylından: xüsusi düymələr (<<c-s>>, <<up>>...), AZ hərfləri, ara şəkillər
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Fayl seaos/testler/redaktor.txt -Gozle 1200
```

Mühit dəyişənləri: `SEA_QRAFIKA=0` — mətn rejimində yığır; `SEA_CEKIRDEK=<fayl>` — başqa
çəkirdək mənbəyi; `SEA_CEK_BIN=<fayl>` — hazır çəkirdək binarı.

`seaos.img` adi xam disk obrazıdır: USB-yə yazıb real kompüterdə də işə salmaq olar
(BIOS/Legacy rejimi lazımdır, UEFI hələ yoxdur).

## Qabığın əmrləri

```
Sistem:  kömək, haqqında, saat, yaddaş, disk, rəng <0-15>, yenidən, söndür, təmizlə
Pəncərə: menyu, pəncərə siyahı, pəncərə yeni saat|fayllar|haqqında,
         pəncərə köçür <n> <x> <y>, pəncərə gizlət <n>, göstər <n>, bağla <n>
Qovluq:  siyahı [yol] (ls), keç <yol> (cd), qovluq (pwd), qovluq_yarat (mkdir),
         fayl_yarat, sil (rm)
Fayl:    yaz <fayl> <mətn>, oxu <fayl> (cat)
Paket:   paket siyahı, paket yüklə <ad>
Sea:     işlət <fayl.sea>   (proqramı SeaOS-un içində kompilyasiya edib işlədir)
Tətbiq:  qeyd <fayl> (redaktor; yoxdursa yaradır), fayllar (fayl meneceri)
Proses:  başlat <fayl.sea>, proseslər (ps), dayandır <pid>;  Ctrl+Tab — pəncərələr arası keçid
Başqa:   əks <mətn>, hesabla 12 + 30, format
```

## Fayllar

| Fayl | Nə edir |
|---|---|
| `as16.sea` | x86 16/32 bitlik assembler (real rejim, qorunan rejimə keçid əmrləri) |
| `yukleyici.sea` | Mərhələ 1 (MBR) və mərhələ 2 (E820, A20, unreal rejim, səhifə cədvəli, VESA, uzun rejim) |
| `xam.sea` | Xam (flat) binar yazıcı — PE/ELF başlığı olmadan |
| `obraz.sea` | Disk obrazını yığır (kompilyatordan asılı deyil) |
| `anbar.sea` | Paket anbarını yığır |
| `qur.sea` / `qur_bin.sea` | Bir addımlı / hazır binarla yığma |
| `isle.ps1` | VirtualBox-da işə salır, klaviatura ilə əmr yazır, ekran şəkli çəkir |
| `cekirdek/cekirdek.sea` | Çəkirdəyin girişi: ekran, klaviatura, qabıq, əmrlər |
| `cekirdek/serif.sea` | **Şrift** — hər hərf naxış sətirləri ilə çəkilib |
| `cekirdek/qrafika.sea` | Kadr buferi kitabxanası (piksel, düzbucaqlı, qradient, mətn) |
| `cekirdek/pencere.sea` | Masaüstü, tapaq, pəncərə, qrafik konsol |
| `cekirdek/sican.sea` | PS/2 siçan sürücüsü və kursor |
| `cekirdek/kesme.sea` | IDT, PIC, PIT və kəsmə işləyiciləri (maşın kodu iş vaxtında yazılır) |
| `cekirdek/disk.sea` | ATA PIO disk sürücüsü |
| `cekirdek/seafs.sea` | SeaFS qovluq sistemi |
| `cekirdek/paket.sea` | SeaPaket paket meneceri |
| `cekirdek/tt.sea` | TrueType şrift mühərriki: TTF oxuma, kontur, rəstrləşdirmə, keş |
| `sriftler/` | Geist-Regular.ttf, GeistMono-Regular.ttf və lisenziya (OFL.txt) |
| `cekirdek/proses.sea` | Proseslər: proses cədvəli, planlayıcı, VM vəziyyətinin dəyişdirilməsi, kətan (proqramların qrafikası) |
| `cekirdek/qeyd.sea` | Qeyd mətn redaktoru, Fayllar meneceri, klaviaturanın fokusdakı pəncərəyə yönləndirilməsi |
| `cekirdek/seaicra.sea` | Sea kompilyatoru + VM-i çəkirdəyə bağlayır (`işlət` əmri) |
| `paketler/` | Paketlərin mənbəyi (`paket.info` + fayllar) |

## Kompilyatordakı "çılpaq metal" rejimi

`SEA_CILPAQ=1` qoyulanda `yerli/x64_kompilyator.sea`:

- idxal cədvəli və PE başlığı yazmır — `seaos/xam.sea` ilə xam binar çıxarır;
- Windows API çağırışlarını (`__winapi`) -1 ilə əvəz edir;
- iş vaxtını aparata bağlayır: yaddaş ayırıcısı fiziki yaddaşı birbaşa götürür,
  çıxış isə çəkirdəyin `__ekran_baytlar()` funksiyasına verilir (yəni `çap et` →
  Sea-da yazılmış ekran sürücüsü);
- yeni aşağı səviyyəli funksiyalar:

```sea
__oxu8/16/32/64(ünvan)          __yaz8/16/32/64(ünvan, dəyər)    # fiziki yaddaş
__io_oxu8/16/32(port)           __io_yaz8/16/32(port, dəyər)     # aparat portları
__dayan()   __kəs_aç()   __kəs_qapat()   __saat_tiki()   __idt_yüklə(ünvan)
```

### İki tələ (sınaqdan çıxan dərslər)

1. **`__` ilə başlayan funksiyalar "xam söz" rejimindədir** — bütün dəyərlər 64 bitlik
   tam ədəddir, orada mətn və siyahı işlətmək olmaz.
2. **`ədəd()` dinamik dəyər qaytarır** — onu qrafika qloballarına (pəncərənin yeri və s.)
   vermək olmaz: `__yaz32` xam ünvan gözləyir, dinamik dəyər isə `2n+1` kimi etiketlidir
   (bir dəfə bu, üç qat yanlış ünvana yazıb prosessoru "triple fault"-a saldı). Çəkirdəkdə
   `mətn_ədəd()` funksiyası var — nəticəsi həmişə ədəd tipindədir.
3. **SSE açılmalıdır:** kəsr ədədlər SSE əmrləri ilə işləyir; `CR4.OSFXSR` qurulmasa
   və `CR0.EM` təmizlənməsə, ilk kəsr əməliyyatı `#UD` verir və sistem donur. Yükləyici
   uzun rejimə keçəndə bunu edir (bir dəfə bu, VM-in işə düşməsini ilişdirmişdi).
4. **Siyahının element tipi də dinamikə düşə bilər** — özünə istinad edən siyahı
   (`pən_sıra = yeni` kimi) `siyahı:hər` olur və indeksi dinamikləşdirir. Pəncərələrin
   rəqəm sahələri buna görə xam yaddaşda (0x450000) saxlanılır.
5. **Lüğətin dəyərləri də dinamik saxlanılır** (`n` → `2n+1`), ona görə
   `__yaz64()`, `__böl()` kimi aşağı səviyyəli funksiyalara lüğət sahəsi vermək olmaz.
   SeaFS-də inode və şriftdə indeks cədvəli məhz buna görə **ədəd siyahısıdır**.

## Diskin düzülüşü

```
sektor 0         boot sektoru (mərhələ 1)
sektor 1..48     mərhələ 2
sektor 49..      çəkirdək (xam binar, 0x100000 ünvanına yüklənir; ~1.4 MB)
sektor 8192..    SeaFS (4 MB) — ilk dəfə `format` əmri ilə qurulur
sektor 16384..   paket anbarı
```

Yaddaş (uzun rejimdə):

```
0x00500          boot məlumatı (ekran, kadr buferi, yaddaş xəritəsi)
0x01000          BIOS E820 yaddaş xəritəsi
0x30000          VESA məlumat blokları (yalnız yüklənmə vaxtı)
0x70000          səhifə cədvəlləri (ilk 4 GB, 2 MB-lıq səhifələr)
0x100000         çəkirdək (Sea kompilyatoru və VM də içindədir)
0x3F0000         stek (aşağı doğru)
0x400000         disk/FS buferləri
0x410000         fayl buferi (64 KB)
0x420000         şrift cədvəli
0x430000         siçan kursorunun altındakı piksellər
0x440000         IDT (256 × 16 bayt)
0x441000         kəsmə işləyicilərinin maşın kodu
0x443000         klaviatura/siçan halqa buferləri, taymer sayğacı
0x1000000        yığın (heap) — 16 MB-dan yuxarı
```

## Kəsmələr necə işləyir

Kəsmə işləyicisi prosessorun gözlədiyi formatda olmalıdır: registrləri özü saxlamalı və
`iretq` ilə qayıtmalıdır. Sea funksiyası birbaşa belə işləyə bilmir, ona görə çəkirdək
işə düşəndə **işləyicilərin maşın kodunu özü yazır** (`cekirdek/kesme.sea`) — yükləyicidə
olduğu kimi, hər baytı Sea-dan:

```sea
kb(0x50)              # push rax
kb(0xEC)              # in al, dx
kb(0x88) kb(0x44) kb(0x13) kb(0x10)   # mov [rbx+rdx+16], al
kb(0x48) kb(0xCF)     # iretq
```

İşləyici yalnız baytı halqa buferinə qoyur və PIC-ə "bitdi" deyir; qalan işi Sea kodu
buferdən oxuyub görür. Beləliklə:

- klaviatura basılışı itmir (əvvəl uzun disk əməliyyatı zamanı itirdi);
- siçan qabıq nə iş görürsə-görsün tərpənir;
- tapaqdakı saat taymer sayğacı ilə hər saniyə yenilənir;
- boş vaxtda prosessor `hlt` ilə dayanır (əvvəl 100% dolu dövr idi).

## SeaOS-un içində Sea proqramları

Çəkirdəyə Sea-nın **öz kompilyatoru** (`kompilyator/kompilyator.sea`) və **Sea-da
yazılmış virtual maşını** (`seavm/*.sea`) birbaşa yığılır. Yəni SeaOS Sea proqramını
özü kompilyasiya edib icra edir:

```
sea> yaz test.sea print 2 * 21
12 bayt yazıldı: test.sea
sea> işlət test.sea
--- test.sea işləyir ---
42
--- bitdi ---
```

Paketdəki nümunələr də işləyir:

```
sea> paket yüklə sea-dili
sea> keç /proqramlar/sea-dili
sea> işlət dovr.sea        # dövrlər, siyahılar
sea> işlət sinif.sea       # siniflər, metodlar
```

Çəkirdək bununla 1.4 MB-a çatdı (əvvəl 240 KB idi): içində parser, bayt-kod
kompilyatoru, VM, standart kitabxana və bütün aparat sürücüləri var.

**Hələ yoxdur:** proqramın içindən `yüklə` (modul) və fayl funksiyaları — onlar
SeaFS-ə bağlanmayıb; proqramlar hələlik tək fayl olmalıdır.

## Növbəti mərhələlər

1. **Pəncərə idarəsi:** siçanla klikləmə, "Başlat" menyusu, pəncərənin yerdəyişməsi,
   bir neçə pəncərə (konsolun məzmunu üçün simvol buferi lazımdır).
3. **Sea proqramlarının icrası:** `seavm/vm.sea` çəkirdəyə salınsın ki, `/proqramlar`-dakı
   `.sea` faylları SeaOS-un içində işləsin.
3. **Çoxməsələlilik:** proseslər, planlayıcı.
4. **Şəbəkə:** virtual kartın sürücüsü, öz TCP/IP yığınımız.
5. **UEFI yükləyici** və real aparatda sınaq.
