# SeaOS

Bu, öz yazdığım Sea dilində yazılmış əməliyyat sistemidir, və burada "Sea-da yazılıb" sözün
hərfi mənasındadır: boot sektorundan tutmuş yükləyiciyə, çəkirdəyə, disk sürücüsünə, fayl
sisteminə, pəncərələrə və mətn redaktoruna qədər hər şeyi Sea proqramları yaradır. C yoxdur.
Assembler də yoxdur. Maşın kodunun baytlarını belə Sea yazır.

Bu repoda yalnız SeaOS-un öz kodu var. Yığmaq üçün Sea-nın alətləri lazımdır
(`sea-vm.exe`, `sea-cilpaq.exe`, kompilyatorun mənbəyi), onlar Sea layihəsinin əsas
reposundadır. Orada bu qovluq `seaos/` adı ilə durur, aşağıdakı əmrləri də həmin reponun
kökündən işlədirəm.

Lisenziya: [LICENSE](LICENSE), bütün hüquqlar qorunur. Şriftlər Geist və Geist Mono-dur,
onlar SIL OFL 1.1 ilədir ([sriftler/OFL.txt](sriftler/OFL.txt)).

![Kilid ekranı](kilid.png)

## Nə var

Sistem kilid ekranı ilə açılır: böyük saat, həftənin günü və tarix. İstənilən düymə və ya
klik onu açır. Sonra masaüstü ekranın öz ölçüsündə gəlir (1920×1200-ə qədər): solda
proqramların nişanları, aşağıda dok, ortada qabıq. Nişana iki dəfə bas, proqram açılacaq.
Fayl sistemi də hazırdır: ilk açılışda sistem diski özü qurur, `sənədlər`, `proqramlar` və
`nümunələr` qovluqlarını yaradır. Heç nəyi formatlamaq lazım deyil.

![SeaOS masaüstü](masaustu.png)

Ekran ikiqat buferlidir: hər şey əvvəlcə yaddaşdakı arxa buferə çəkilir, sonra bir dəfəyə
ekrana köçürülür. Pəncərəni sürüşdürəndə titrəmə, yarımçıq kadr olmur. Saniyədə bir dəfə
yenilənən hissələr (dokdakı saat, monitor) yalnız öz sahəsini köçürür.

![Axtar](axtar.png)

**Axtar.** Win düyməsi (və ya dokdakı böyüdücü) axtarış panelini açır. Yazdıqca proqramlar,
qovluqlar və fayllar süzülür, əvvəl adı yazdığınla başlayanlar gəlir. Oxlarla seçirsən,
Enter açır: proqram işə düşür, qovluq Fayllar-da, fayl Qeyd-də açılır. Kiçik-böyük hərf
fərqi yoxdur, Azərbaycan hərfləri də daxil.

![Başlat menyusu](menyu.png)

**Başlat.** Proqramların şəbəkəsi, yuxarıda axtarış sətri, aşağıda kilidləmək, yenidən
başlatmaq və söndürmək. Menyu açıqkən yazmağa başlasan, birbaşa axtarışa keçir. Söndür
düyməsi virtual maşının enerjisini ACPI portu ilə həqiqətən kəsir.

**Pəncərələr.** Hər pəncərədə üç düymə var: böyüt, gizlət, bağla. Başlığa iki dəfə klik və ya
`Ctrl+↑` də böyüdür. `Ctrl+←` və `Ctrl+→` pəncərəni ekranın sol və ya sağ yarısına
yapışdırır, `Ctrl+↓` əvvəlki ölçüyə qaytarır. Pəncərəni siçanla ekranın kənarına aparıb
buraxmaq da eyni şeyi edir (yuxarı kənar böyüdür). Sağ-alt küncdən dartıb ölçünü dəyişmək olur. Terminalın ölçüsü dəyişəndə
içindəki mətn itmir. Sağ yuxarıda bildirişlər çıxır (proses bitəndə, ayar dəyişəndə) və beş
saniyədən sonra özü yox olur. Masaüstündə sağ klik kiçik menyu açır: terminal, fayllar, yeni
qeyd, axtarış, növbəti divar kağızı, kilid. Pəncərənin üstündə isə böyüt, gizlət, bağla.

![Təqvim](teqvim.png)

Dokdakı saata klik təqvimi açır: ayın günləri, bu gün seçilmiş, həftə sonu qırmızı. Oxlarla və
ya `<` `>` düymələri ilə ay dəyişir. Qabıqda `təqvim` əmri də var.

![Pəncərələr yan-yana](yapisma.png)

![Saat](saat.png)

**Saat.** Əqrəbli siferblat və altında rəqəmli saat. Əqrəblərin bucağı üçün üzən nöqtə
lazım olmadı: 60 dəyərlik sinus cədvəli tam ədədlərlə (×1000) yazılıb.

**İlan.** Diskdə hazır oyun, `/nümunələr/ilan.sea`. Adi Sea proqramıdır, öz prosesində
işləyir, masaüstündə nişanı var. Oxlar və ya WASD, Boşluq ilə yenidən.

![Kalkulyator və Sistem monitoru](proqramlar.png)

**Kalkulyator.** Klaviatura və siçanla işləyir. Hesabı üzən nöqtə ilə yox, 10000-ə vurulmuş
tam ədədlərlə aparır, ona görə `0,1 + 0,2` həqiqətən `0,3` verir. Böyük ədədləri `1 234 567`
kimi qruplayır, sıfıra bölməyə "olmaz" deyir.

**Sistem monitoru.** Prosessor yükünü son 60 saniyə üçün qrafiklə göstərir. Yükü belə
ölçürəm: sistem boş qalanda `hlt` ilə yatır, yatdığı vaxtı TSC ilə toplayıram, saniyədə bir
dəfə "məşğul" payını hesablayıram. Yanında işləmə vaxtı, yaddaş, disk, ekran və işləyən
proseslərin siyahısı.

![Brauzer: dünyanın ilk veb saytı](brauzer.png)

**Şəbəkə və Brauzer.** SeaOS internetə öz yolu ilə çıxır. Çəkirdək PCI şinini gəzir, Intel
E1000 (82540EM) kartını tapır və onu öz sürücüsü ilə işə salır: qəbul və göndərmə halqaları,
DMA, MAC ünvanı. Üstündə öz IP yığınım işləyir: Ethernet, ARP, IPv4, ICMP, UDP, DHCP, DNS və
TCP. Açılışda sistem DHCP ilə ünvan alır, qabıqda `ping`, `dns`, `veb` əmrləri var.

Brauzer səhifəni HTTP ilə yükləyir, yönləndirmələri izləyir, HTML-dən başlığı, görünən mətni
və keçidləri çıxarır, mətni pəncərənin eninə görə sarıyır. Keçidlər `[n]` kimi görünür: Tab
seçir, Enter açır, Backspace geri qaytarır, `Ctrl+S` səhifəni `/sənədlər`-ə saxlayır. Qabıqda
`endir` əmri wget kimi işləyir: ünvanı yükləyib faylı diskə yazır. Şəkildə dünyanın ilk veb saytı açılıb, CERN-in
1991-ci il səhifəsi. Hələ olmayan şey: HTTPS. Bunun üçün TLS lazımdır, onu da Sea-da yazmaq
istəyirəm, amma bu ayrıca böyük işdir.

```
sea> ping 10.0.2.2
  cavab 10.0.2.2: seq=1 vaxt=0.1 ms
sea> dns seabuhi.com
seabuhi.com → 172.67.203.120   (130 ms)
sea> veb example.com
HTTP/1.1 200 OK   892 bayt, 229 ms
  Example Domain
```

![Ayarlar](ayarlar.png)

![Haqqında](haqqinda.png)

**Haqqında.** Sistemin kartı: versiya, prosessor, yaddaş və yığın, ekran, disk, şəbəkə ünvanı,
işləmə vaxtı, çəkirdəyin ölçüsü. Panellərin (Başlat, Axtar, dok, bildirişlər) arxası
bulanıqlaşır, şüşə kimi görünür.

**Ayarlar.** Altı divar kağızı (Gecə, Okean, Gün batımı, Meşə, Bənövşəyi, Qrafit) və altı
aksent rəngi. Seçim `/sistem/ayarlar.txt`-yə yazılır və növbəti açılışda geri gəlir.

![Eyni anda işləyən proseslər](prosesler.png)

**Proseslər.** Bir neçə Sea proqramı eyni anda işləyir, hər biri öz pəncərəsində. Şəkildə
eyni vaxtda üç proqram gedir: toplar animasiyası, sayğac və redaktordan başlatdığım proqram.
Hər prosesin öz VM vəziyyəti var (stek, çərçivələr, qloballar), VM də dövrün hər geri
qayıdışını sayır və 2000-ə çatanda proqramı təhlükəsiz bir yerdə dayandırıb növbəni
növbəti prosesə verir, ona görə sonsuz dövrə düşən proqram da sistemi kilidləmir.
`gözlə(500)` isə prosesi yarım saniyəlik yatırdır. Prosessor boşa fırlanmır.

Proqram öz pəncərəsinə çəkə bilir:

```sea
nə qədər ki doğru
    fon(rgb(10, 14, 26))
    dairə(siçan_x(), siçan_y(), 20, rgb(80, 140, 250))
    yazı(12, 10, "salam", rgb(220, 230, 240))
    kadr()
bitdi
```

Başqa funksiyalar: `düzbucaq`, `xətt`, `piksel`, `klaviş`, `siçan_basılıb`, `ekran_eni`,
`ekran_hündürlüyü`. `fayl_oxu`, `fayl_yaz`, `fayl_var` SeaFS-ə gedir, yəni proqram öz
məlumatını diskdə saxlaya bilir (İlan rekordu belə saxlayır). Diskdə nümunələr hazır durur: `/nümunələr/toplar.sea`, `say.sea`,
`rəssam.sea`.

![Qeyd redaktoru](redaktor.png)

**Qeyd.** Mətn redaktoru. Sea kodunu rəngləyir, sətirləri nömrələyir, Enter-də girintini
saxlayır. `Ctrl+S` saxlayır, `Ctrl+R` faylı ayrıca proses kimi işə salır, `Ctrl+W` bağlayır.
`Shift` + oxlar seçir, `Ctrl+A` hamısını seçir, `Ctrl+C` / `Ctrl+X` / `Ctrl+V` kopyalayır, kəsir,
yapışdırır. Mübadilə buferi sistem üçün birdir: Qeyd-də kopyaladığını qabığa da yapışdırmaq
olur. `Ctrl+F` axtarışdır: yazdıqca tapır, Enter növbətiyə keçir, sonda başa qayıdır, böyük-kiçik
hərf fərqi yoxdur. `Ctrl+Z` geri alır: hər pəncərədə 16 addım, ardıcıl yazılan hərflər bir
addım sayılır.
Mətn yaddaşda Unicode kodları kimi durur, diskə UTF-8 gedir, ona görə ə, ş, ğ heç bir
problemsiz işləyir.

![Fayllar](fayllar.png)

**Fayllar.** Fayl meneceri. Oxlar, Enter, Backspace. Qovluğa girir, faylı Qeyd-də açır.
`Ctrl+N` yeni qovluq, `Ctrl+T` yeni mətn faylı yaradır, ikisi də dərhal ad dəyişmə rejimində
açılır. `F2` adı yerindəcə dəyişir, `Delete` silir (ikinci basışla, səhvən silinməsin deyə).

**Şriftlər.** Mətni öz TrueType mühərrikim çəkir (`cekirdek/tt.sea`). O, TTF faylını oxuyur,
konturları (kompozit hərflər də daxil) xəttlərə çevirir və hamarlayıb rəstrləşdirir: hər piksel
sətrində 4 alt-sətir, üfüqi örtük isə dəqiq hesablanır. Hazır hərflər keşdə qalır. Əvvəllər 8×14
bitmap şriftim var idi, amma piksel-piksel görünürdü. O, indi ehtiyat yol kimi qalıb.

**Klaviatura.** Azərbaycan düzəni var, `Ctrl+Boşluq` ilə dəyişir (dokda da EN/AZ düyməsi var).
Oxlar, Home/End, PgUp/PgDn, Ctrl kombinasiyaları işləyir. `Ctrl+Tab` pəncərələr arasında keçir.

Altında qalan hissələr:

- yükləyici: 512 baytlıq MBR, E820, A20, unreal rejim, 4 GB səhifə cədvəli, 64 bitlik uzun
  rejim, VESA (ən böyük 32 bitlik rejim, 1920×1200-ə qədər)
- kəsmələr: IDT, PIC, 100 Hz-lik PIT. İşləyicilərin maşın kodunu çəkirdək açılanda özü yazır
- disk: ATA PIO, LBA28
- SeaFS: öz fayl sistemim (super blok, blok xəritəsi, inode, qovluqlar). Fayl 2 MB-a qədər
  ola bilər: 10 birbaşa, 64 dolayı və 64 × 64 ikiqat dolayı blok
- SeaPaket: diskdəki anbardan paket quraşdırmaq
- PS/2 siçan və klaviatura, CMOS saatı
- zibil yığıcı: Sea-nın konservativ yığıcısı çəkirdəkdə də işləyir (köklər: stek,
  registrlər, qloballar). Onsuz hər ekran yeniləməsi yaddaşda iz qoyurdu və bir neçə saatdan
  sonra yığın divar kağızının keşinə çatırdı. İndi 6 milyon müvəqqəti mətndən sonra da yığın
  bir neçə MB-da qalır, işləyən proseslər də sağ qalır
- VESA alınmasa, sistem 80×25 mətn rejimində açılır

## Yığmaq və işə salmaq

```bash
# bir addımda (kompilyator mənbəyindən)
SEA_CILPAQ=1 ./sea-vm.exe seaos/qur.sea

# və ya iki addımda, daha tez
SEA_CILPAQ=1 ./seaos/sea-cilpaq.exe seaos/cekirdek/cekirdek.sea -o seaos/cekirdek.bin
./sea-vm.exe seaos/qur_bin.sea

# VirtualBox-da pəncərə ilə aç
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Pencere -Qalsin
```

Çəkirdəyi yığmaq təxminən 9 saniyə çəkir, obraz isə bir saniyədən tez hazır olur.
`isle.ps1` VM-i hər dəfə sıfırdan yaradır. Monitorun fiziki ölçüsünü özü tapır (Windows-un
125-150% böyütməsinə baxmadan), SeaOS-u həmin ölçüdə açır, VirtualBox isə tam ekranda 1:1
göstərir, ona görə şəkil dartılmır, piksel görünmür. Tam ekrandan çıxmaq: sağ Ctrl + F.
İstəsən klaviaturadan əmr yazıb ekran şəkli də çəkir:

```bash
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Yaz "ls|saat"
powershell -ExecutionPolicy Bypass -File seaos/isle.ps1 -Fayl seaos/testler/prosesler.txt
```

Ssenari faylında `<<c-s>>`, `<<up>>`, `<<c-tab>>` kimi xüsusi düymələr və `<<sekil:ad>>`
(ara şəkil) yazmaq olur. Azərbaycan hərflərini skript özü AZ düzənində basır.

`seaos.img` adi xam disk obrazıdır. USB-yə yazıb real kompüterdə də açmaq olar, amma BIOS
(Legacy) rejimi lazımdır. UEFI hələ yoxdur.

Mühit dəyişənləri: `SEA_QRAFIKA=0` mətn rejimi üçün yığır, `SEA_CEKIRDEK=<fayl>` başqa
çəkirdək mənbəyi götürür, `SEA_CEK_BIN=<fayl>` hazır binarla yığır.

## Qabığın əmrləri

```
Sistem:   kömək, haqqında, saat, yaddaş, disk, rəng <0-15>, yenidən, söndür, kilid, təmizlə
Pəncərə:  menyu, pəncərə siyahı | yeni | köçür | gizlət | göstər | bağla, bildir <mətn>
Qovluq:   siyahı (ls), keç (cd), qovluq (pwd), qovluq_yarat (mkdir), fayl_yarat, sil (rm)
Fayl:     yaz <fayl> <mətn>, oxu <fayl> (cat)
Proqram:  qeyd <fayl>, fayllar, kalkulyator, monitor, ayarlar, işlət <fayl.sea>, başlat <fayl.sea>
Proses:   proseslər (ps), dayandır <pid>
Paket:    paket siyahı, paket yüklə <ad>
Şəbəkə:   şəbəkə (ip), pci, dhcp, dns <ad>, ping <ip|ad>, veb <ad[/yol]>, brauzer [ad],
          endir <ünvan> [fayl]
Başqa:    əks <mətn>, hesabla 12 + 30, təqvim, ölç, yaddaş_sınaq, format (diski sıfırlayır)
```

Qabıqda `Tab` əmrin və ya fayl yolunun qalanını yazır (`oxu /sə` + Tab → `/sənədlər/`),
bir neçə variant olanda onları göstərir.

`işlət` proqramı qabığın özündə işlədir (proqram `daxil_et()` ilə soruşa bilir), `başlat`
isə ayrıca pəncərədə, fonda işə salır.

## Fayllar

| Fayl | Nə edir |
|---|---|
| `as16.sea` | 16/32 bitlik x86 assembler |
| `yukleyici.sea` | MBR və ikinci mərhələ |
| `xam.sea` | başlıqsız binar yazıcı |
| `obraz.sea` | disk obrazını yığır |
| `anbar.sea` | paket anbarını yığır |
| `qur.sea`, `qur_bin.sea` | yığma skriptləri |
| `isle.ps1` | VirtualBox-da işə salır və sınayır |
| `cekirdek/cekirdek.sea` | çəkirdəyin girişi, klaviatura, qabıq |
| `cekirdek/pencere.sea` | masaüstü, dok, pəncərələr, nişanlar |
| `cekirdek/qrafika.sea` | kadr buferi: piksel, düzbucaq, qradient |
| `cekirdek/tt.sea` | TrueType mühərriki |
| `cekirdek/serif.sea` | köhnə bitmap şrift |
| `cekirdek/proses.sea` | proseslər, planlayıcı, kətan |
| `cekirdek/proqramlar.sea` | Kalkulyator, Sistem monitoru, Ayarlar |
| `cekirdek/axtar.sea` | Axtar paneli |
| `cekirdek/interfeys.sea` | kilid ekranı, bildirişlər, Başlat menyusu, söndürmə |
| `cekirdek/kontekst.sea` | sağ klik menyusu, analoq saat |
| `cekirdek/teqvim.sea` | təqvim, pəncərə yapışdırma, redaktorda geri al |
| `cekirdek/sebeke.sea` | PCI, E1000 sürücüsü, ARP, IPv4, ICMP, UDP, DHCP, DNS |
| `cekirdek/veb.sea` | TCP, HTTP, HTML-dən mətn |
| `cekirdek/brauzer.sea` | Brauzer |
| `cekirdek/qeyd.sea` | Qeyd redaktoru və Fayllar |
| `cekirdek/kesme.sea` | IDT, PIC, PIT |
| `cekirdek/disk.sea` | ATA sürücüsü |
| `cekirdek/seafs.sea` | SeaFS |
| `cekirdek/paket.sea` | SeaPaket |
| `cekirdek/sican.sea` | siçan və kursor |
| `cekirdek/seaicra.sea` | Sea kompilyatorunu və VM-i çəkirdəyə bağlayır |
| `sriftler/` | Geist, Geist Mono, OFL.txt |
| `paketler/` | paketlərin mənbəyi |
| `testler/` | `isle.ps1` üçün ssenarilər |

## Diskin və yaddaşın düzülüşü

```
sektor 0          boot sektoru
sektor 1..48      ikinci mərhələ
sektor 49..       çəkirdək (~1.5 MB, 0x100000-a yüklənir)
sektor 8192..     SeaFS, 4 MB (ilk açılışda sistem özü qurur)
sektor 16384..    paket anbarı
sektor 20480..    şriftlər
```

```
0x00500       boot məlumatı (ekran, kadr buferi, yaddaş xəritəsi)
0x70000       səhifə cədvəlləri
0x100000      çəkirdək
0x400000      disk və fayl buferləri
0x440000      IDT, kəsmə kodu, klaviatura və siçan buferləri
0x450000      pəncərələrin sahələri (və böyütməzdən əvvəlki ölçüləri)
0x5A0000      terminalın xanaları: kod və rəng
0x600000      redaktorun mətni (pəncərə başına 256 KB)
0x800000      şrift faylları, sonra hərf keşi
0x1000000     yığın (heap)
0x20000000    proseslərin kətanları
0x30000000    arxa bufer (ikiqat bufer üçün)
0x38000000    mübadilə buferi
0x39000000    redaktorun geri al surətləri
0x3B000000    şəbəkə: deskriptor halqaları, paket buferləri, veb səhifə
0x3C000000    zibil yığıcının bayt xəritəsi
0x3D000000    zibil yığıcının işarələmə steki
```

## Kəsmələr

Kəsmə işləyicisi registrləri saxlamalı və `iretq` ilə qayıtmalıdır. Sea funksiyası bunu
edə bilmir, ona görə çəkirdək açılanda işləyicilərin maşın kodunu baytbabayt özü yazır:

```sea
kb(0x50)                              # push rax
kb(0xEC)                              # in al, dx
kb(0x88) kb(0x44) kb(0x13) kb(0x10)   # mov [rbx+rdx+16], al
kb(0x48) kb(0xCF)                     # iretq
```

İşləyici yalnız baytı halqa buferinə qoyur, qalanını Sea kodu oxuyur. Əvvəllər belə deyildi:
disk uzun müddət oxuyanda basdığım düymələr itirdi, prosessor isə heç nə etmədən də 100%
yüklənirdi, çünki klaviaturanı dövrdə soruşurdum. İndi boşda `hlt` ilə yatır.

## Yolda öyrəndiklərim

Kompilyatorun `SEA_CILPAQ=1` rejimi PE başlığı yazmır, yaddaşı birbaşa götürür və `çap et`
çıxışını çəkirdəyin `__ekran_baytlar()` funksiyasına verir. Aşağı səviyyə üçün
`__oxu8..64`, `__yaz8..64`, `__io_oxu/yaz`, `__dayan`, `__kəs_aç` var. Bu rejimdə bir neçə
dəfə ilişdim:

- `__` ilə başlayan funksiyalarda hər şey xam 64 bitlik ədəddir, mətn və siyahı olmaz.
- `ədəd()` dinamik dəyər qaytarır, yəni `n` yaddaşda `2n+1` kimi durur. Bir dəfə belə dəyəri
  pəncərənin koordinatı kimi birbaşa `__yaz32`-yə verdim, o da üç qat uzaqdakı ünvana yazdı
  və prosessor triple fault-a düşüb yenidən başladı. Xeyli axtardım. Ona görə çəkirdəkdə
  `mətn_ədəd()` var.
- SSE açılmasa, ilk kəsr əməliyyatı `#UD` verir və sistem donur. Yükləyici `CR4.OSFXSR`-i
  qurur.
- Siyahıdakı və lüğətdəki dəyərlər də dinamikə düşə bilər. Pəncərələrin sahələrini buna
  görə xam yaddaşda saxlayıram.
- Sinif sahəsini tipli qlobala mənimsətmək (`st = v.st`) qlobalın tipini "hər"-ə çevirdi,
  VM-in əsas dövrü isə registr çatışmazlığına görə yığılmadı. Proseslərin vəziyyəti buna
  görə tipli siyahılardadır.
- Dinamik tip yoluxucudur. Terminalın buferini bir siyahıdan o birinə köçürən bir sətir
  yazdım, dəyərlər "hər" oldu, oradan qrafika funksiyalarının rəng parametrlərinə keçdi və
  bütün sistemdə rənglər iki qat oldu, TrueType şrift isə ümumiyyətlə yüklənmədi. Xəta bir
  yerdə, əlamət tamam başqa yerdə idi. İndi terminalın xanaları xam yaddaşdadır.
- Kalkulyatorun ilk variantı mətni baytlara açıb ədəd yığırdı, çəkirdəkdə isə həmin baytlar
  dinamik gəlirdi: `1234,5 × 2` əvəzinə `2469,0001 × 4,0001` çıxırdı. Bunun içində `2n+1`
  aydın görünür. Yeni variant ümumiyyətlə mətn ayrıştırmır, hər düymə ədədi birbaşa dəyişir.
- Bütün modullar bir ad sahəsindədir. Başlat menyusu üçün `BM_EN = 600` yazdım, çəkirdəkdə
  isə `BM_EN = 16` artıq açılış məlumatında ekranın eninin yeri idi. Menyu 16 piksel enində
  çəkildi.

## Sonra nə var

- proqramları çəkirdəkdən ayırmaq: ring 3 və sistem çağırışları
- TLS, yəni HTTPS (kriptoqrafiya da Sea-da)
- proqramın içindən `yüklə` (indi proqram tək fayl olmalıdır)
- UEFI yükləyici, real kompüterdə sınaq
