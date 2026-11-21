# SeaOS — Sea dilində yazılmış əməliyyat sistemi

Boot sektorundan qabığa qədər **hər şey Sea dilindədir**. Nə C, nə assembler (nasm/gas),
nə linker, nə də hazır kitabxana: maşın kodunun hər baytını Sea-da yazılmış kompilyator
və assembler özü yığır.

```
proqram.sea
   ↓  kompilyator/kompilyator.sea      (parser — Sea-da)
   ↓  yerli/x64_kompilyator.sea        (AST → x86-64 maşın kodu — Sea-da)
   ↓  seaos/xam.sea                    (xam binar yazıcı — Sea-da)
cekirdek.bin  →  seaos/yukleyici.sea   (boot sektoru + uzun rejimə keçid — Sea-da)
   ↓  seaos/qur.sea                    (disk obrazı — Sea-da)
seaos.img  →  virtual maşın / real kompüter
```

## İndiyə qədər işləyənlər

| Hissə | Vəziyyət |
|---|---|
| **Yükləyici** | BIOS boot sektoru (512 bayt), E820 yaddaş xəritəsi, A20, unreal rejim, çəkirdəyi 1 MB-a yükləmə, 4 GB eyniləşdirilmiş səhifə cədvəli, **uzun rejim (64 bit)** |
| **Çəkirdək** | Uzun rejimdə Sea proqramı kimi işləyir; öz yaddaş ayırıcısı, istisnalar, mətnlər, siyahılar, lüğətlər, siniflər |
| **Ekran** | VGA mətn rejimi 80×25, rənglər, sürüşdürmə, aparat kursoru, UTF-8 → ekran çevirməsi |
| **Klaviatura** | PS/2, sorğu (polling) ilə, shift/caps, skan kodu cədvəli |
| **Disk** | ATA PIO (LBA28) oxuma/yazma, IDENTIFY, kəsməsiz rejim (nIEN) |
| **SeaFS** | Öz qovluq sistemimiz: super blok, blok xəritəsi, inode cədvəli, qovluqlar, fayl oxuma/yazma, silmə, yollar |
| **SeaPaket** | Paket anbarı diskdə; `paket siyahı`, `paket yüklə` — fayllar `/proqramlar/<ad>/`-a açılır |
| **Qabıq** | 20-dən çox əmr (aşağıda), Azərbaycan və latın yazılışı |
| **Saat** | CMOS real vaxt saatı (tarix və saat) |

## Yığmaq və işə salmaq

```bash
# disk obrazını yığ (repo kökündən)
SEA_CILPAQ=1 ./sea-vm.exe seaos/qur.sea          # → seaos/seaos.img

# VirtualBox-da işə sal və ekran şəklini çək
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Pencere -Qalsin

# avtomatik sınaq: əmrləri yazıb nəticəni şəkilə alır
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Yaz "format|ls|saat"
```

`seaos.img` adi xam disk obrazıdır: USB-yə yazıb real kompüterdə də işə salmaq olar
(BIOS/Legacy rejimi lazımdır, UEFI hələ yoxdur).

## Qabığın əmrləri

```
Sistem:  kömək, haqqında, saat, yaddaş, disk, rəng <0-15>, yenidən, söndür, təmizlə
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
| `yukleyici.sea` | Mərhələ 1 (MBR) və mərhələ 2 (E820, A20, unreal rejim, səhifə cədvəli, uzun rejim) |
| `xam.sea` | Xam (flat) binar yazıcı — PE/ELF başlığı olmadan |
| `anbar.sea` | Paket anbarını yığır (kompüter tərəfdə) |
| `qur.sea` | Hər şeyi yığıb `seaos.img` yaradır |
| `isle.ps1` | VirtualBox-da işə salır, klaviatura ilə əmr yazır, ekran şəkli çəkir |
| `cekirdek/cekirdek.sea` | Çəkirdəyin girişi: ekran, klaviatura, qabıq, əmrlər |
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
- yeni aşağı səviyyəli funksiyalar əlavə olunur:

```sea
__oxu8/16/32/64(ünvan)          __yaz8/16/32/64(ünvan, dəyər)    # fiziki yaddaş
__io_oxu8/16/32(port)           __io_yaz8/16/32(port, dəyər)     # aparat portları
__dayan()   __kəs_aç()   __kəs_qapat()   __saat_tiki()   __idt_yüklə(ünvan)
```

**Diqqət:** adı `__` ilə başlayan funksiyalar "xam söz" rejimindədir (bütün dəyərlər
64 bitlik tam ədəddir) — orada mətn və siyahı işlətmək olmaz. Lüğətin dəyərləri də
dinamik (etiketli) saxlanılır, ona görə `__yaz64()`-ə lüğət sahəsi yox, ədəd siyahısının
elementi verilməlidir (SeaFS-də inode məhz buna görə siyahıdır).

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
0x00500          boot məlumatı (ekran, yaddaş xəritəsi, çəkirdəyin ölçüsü)
0x01000          BIOS E820 yaddaş xəritəsi
0x70000          səhifə cədvəlləri (ilk 4 GB, 2 MB-lıq səhifələr)
0x80000-0x9F000  stek
0x100000         çəkirdək
0x200000         disk/FS buferləri
0x1000000        yığın (heap) — 16 MB-dan yuxarı
```

## Növbəti mərhələlər

1. **Kəsmələr (IDT, PIC):** klaviatura və taymer kəsmələri — sorğu əvəzinə.
2. **Qrafika rejimi:** VESA kadr buferi, öz şriftimiz (Azərbaycan hərfləri ilə),
   pəncərələr, siçan — "Windows görünüşü".
3. **Sea proqramlarının icrası:** `seavm/vm.sea` çəkirdəyə salınsın ki, `/proqramlar`-dakı
   `.sea` faylları SeaOS-un içində işləsin.
4. **Çoxməsələlilik:** proseslər, planlayıcı.
5. **Şəbəkə:** virtual kartın sürücüsü, öz TCP/IP yığınımız.
6. **UEFI yükləyici** və real aparatda sınaq.
