# SeaOS — Sea dilində yazılmış əməliyyat sistemi

Boot sektorundan qrafik interfeysə qədər **hər şey Sea dilindədir**. Nə C, nə assembler
(nasm/gas), nə linker, nə hazır şrift, nə də hazır kitabxana: maşın kodunun hər baytını,
hər hərfin hər pikselini özümüz yazmışıq.

```
cekirdek.sea
   ↓  kompilyator/kompilyator.sea      (parser — Sea-da)
   ↓  yerli/x64_kompilyator.sea        (AST → x86-64 maşın kodu — Sea-da)
   ↓  seaos/xam.sea                    (başlıqsız binar — Sea-da)
cekirdek.bin  →  seaos/yukleyici.sea   (boot sektoru + uzun rejim + VESA — Sea-da)
   ↓  seaos/qur.sea                    (disk obrazı — Sea-da)
seaos.img  →  virtual maşın / real kompüter
```

![SeaOS](ekran-qrafika.png)

## İşləyənlər

| Hissə | Vəziyyət |
|---|---|
| **Yükləyici** | BIOS boot sektoru (512 bayt), E820 yaddaş xəritəsi, A20, unreal rejim, çəkirdəyi 1 MB-a yükləmə, 4 GB eyniləşdirilmiş səhifə cədvəli, **uzun rejim (64 bit)**, **VESA 1024×768×32** |
| **Çəkirdək** | Uzun rejimdə Sea proqramı kimi işləyir: öz yaddaş ayırıcısı, istisnalar, mətnlər, siyahılar, lüğətlər, siniflər |
| **Qrafika** | Xətti kadr buferi: piksel, düzbucaqlı, qradient, çərçivə, blok köçürmə |
| **Şrift** | **Öz şriftimiz** — 8×14 xana, 113 hərf, Azərbaycan hərfləri (ə ı ö ü ş ç ğ İ Ə) daxil |
| **Masaüstü** | Qradientli fon, başlıq zolaqlı pəncərə, kölgə, tapaq (taskbar), "Başlat" düyməsi, canlı saat |
| **Pəncərə idarəsi** | Siçanla başlıqdan sürükləmə, kiçilt/bağla düymələri, tapaqdan geri açma, "Başlat" menyusu (7 əmr); konsolun məzmunu simvol buferindədir, ona görə pəncərə tərpənəndə bərpa olunur |
| **Konsol** | Pəncərənin içində mətn terminalı: sürüşdürmə, rənglər, kursor |
| **Siçan** | PS/2 siçan (sorğu ilə), öz kursor şəkli, fon bərpası |
| **Klaviatura** | PS/2, shift/caps, skan kodu cədvəli, kəsmə ilə halqa buferi |
| **Kəsmələr** | IDT (256 giriş), PIC yenidən xəritələnib (IRQ → 32..47), PIT 100 Hz; işləyicilərin maşın kodunu çəkirdək özü yazır; boş vaxtda prosessor `hlt` ilə dayanır |
| **Disk** | ATA PIO (LBA28) oxuma/yazma, IDENTIFY, kəsməsiz rejim (nIEN) |
| **SeaFS** | Öz qovluq sistemimiz: super blok, blok xəritəsi, inode cədvəli, qovluqlar, fayllar |
| **SeaPaket** | Paket anbarı diskdə; `paket siyahı`, `paket yüklə` → `/proqramlar/<ad>/` |
| **Qabıq** | 25-dən çox əmr, Azərbaycan və latın yazılışı |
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
```

Mühit dəyişənləri: `SEA_QRAFIKA=0` — mətn rejimində yığır; `SEA_CEKIRDEK=<fayl>` — başqa
çəkirdək mənbəyi; `SEA_CEK_BIN=<fayl>` — hazır çəkirdək binarı.

`seaos.img` adi xam disk obrazıdır: USB-yə yazıb real kompüterdə də işə salmaq olar
(BIOS/Legacy rejimi lazımdır, UEFI hələ yoxdur).

## Qabığın əmrləri

```
Sistem:  kömək, haqqında, saat, yaddaş, disk, rəng <0-15>, yenidən, söndür, təmizlə
Pəncərə: menyu, pəncərə köçür <x> <y>, pəncərə gizlət, pəncərə göstər
Qovluq:  siyahı [yol] (ls), keç <yol> (cd), qovluq (pwd), qovluq_yarat (mkdir),
         fayl_yarat, sil (rm)
Fayl:    yaz <fayl> <mətn>, oxu <fayl> (cat)
Paket:   paket siyahı, paket yüklə <ad>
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
3. **Lüğətin dəyərləri də dinamik saxlanılır** (`n` → `2n+1`), ona görə
   `__yaz64()`, `__böl()` kimi aşağı səviyyəli funksiyalara lüğət sahəsi vermək olmaz.
   SeaFS-də inode və şriftdə indeks cədvəli məhz buna görə **ədəd siyahısıdır**.

## Diskin düzülüşü

```
sektor 0         boot sektoru (mərhələ 1)
sektor 1..48     mərhələ 2
sektor 49..      çəkirdək (xam binar, 0x100000 ünvanına yüklənir)
sektor 2048..    SeaFS (4 MB) — ilk dəfə `format` əmri ilə qurulur
sektor 10240..   paket anbarı
```

Yaddaş (uzun rejimdə):

```
0x00500          boot məlumatı (ekran, kadr buferi, yaddaş xəritəsi)
0x01000          BIOS E820 yaddaş xəritəsi
0x30000          VESA məlumat blokları (yalnız yüklənmə vaxtı)
0x70000          səhifə cədvəlləri (ilk 4 GB, 2 MB-lıq səhifələr)
0x80000-0x9F000  stek
0x100000         çəkirdək
0x200000         disk/FS buferləri
0x210000         fayl buferi (64 KB)
0x220000         şrift cədvəli
0x230000         siçan kursorunun altındakı piksellər
0x240000         IDT (256 × 16 bayt)
0x241000         kəsmə işləyicilərinin maşın kodu
0x243000         klaviatura/siçan halqa buferləri, taymer sayğacı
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

## Növbəti mərhələlər

1. **Pəncərə idarəsi:** siçanla klikləmə, "Başlat" menyusu, pəncərənin yerdəyişməsi,
   bir neçə pəncərə (konsolun məzmunu üçün simvol buferi lazımdır).
3. **Sea proqramlarının icrası:** `seavm/vm.sea` çəkirdəyə salınsın ki, `/proqramlar`-dakı
   `.sea` faylları SeaOS-un içində işləsin.
3. **Çoxməsələlilik:** proseslər, planlayıcı.
4. **Şəbəkə:** virtual kartın sürücüsü, öz TCP/IP yığınımız.
5. **UEFI yükləyici** və real aparatda sınaq.
