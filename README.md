# 🛡️ 8086 Tank Savaşı Pro (Assembly Tank Battle)

16-bit **x86 (8086) Assembly** diliyle geliştirilmiş, doğrudan video belleği (`0B800h`) üzerinden yüksek performansla çalışan, yapay zekalı düşman tankına ve kalıcı rekor kayıt sistemine sahip retro arcade tank oyunu.

---

## 🎯 Oyunun Amacı

Sınırlı sayıdaki **25 mermin** tükenmeden ve **3 can hakkını** kaybetmeden, arenada 4 yöne devriye gezen **5 cana sahip** düşman tankını (`H`) imha etmek ve en yüksek skoru elde etmektir.

---

## 🎮 Nasıl Oynanır?

| Tuş | İşlev |
| :--- | :--- |
| **`W` / `A` / `S` / `D`** | Tankı Yukarı / Sola / Aşağı / Sağa hareket ettirir ve namluyu o yöne çevirir |
| **`SPACE` (Boşluk)** | Namlunun baktığı yöne doğru ateş eder (Aynı anda havada 1 mermi bulunabilir) |
| **`1`** | Oyun sonu ekranında oyunu yeniden başlatır |
| **`ESC`** | Oyundan çıkar ve DOS ekranına döner |

### Taktiksel Kurallar
* **Siper Kullanımı:** Arenadaki sarı tuğla bloklar (`▒`) hem senin hem de düşmanın mermilerini durdurur. Ateş hattından kaçmak için siperlerin arkasına saklanabilirsin.
* **Havada Mermi Savunması:** Düşman sana ateş ettiğinde kendi mermini onun mermisine doğru sıkarak iki mermiyi havada çarpıştırıp yok edebilirsin.
* **Akıllı Düşman Yapay Zekası:** Düşman tankı haritada 4 yöne devriye gezer, duvarlara sıkışmadan yön değiştirir ve seninle yatay veya dikey hizaya geldiğinde (önünde engel yoksa) 4 yöne ateş edebilir.

---

## 🏆 Puanlama Sistemi

Oyun içi aksiyonlar ve bölüm sonu hayatta kalma performansına göre skor hesaplanır (Maksimum skor sınırı: `250`):

* **Düşmana İsabet Ettirme:** `+20 Puan`
* **Havada Rakip Mermiyi Vurma:** `+5 Puan`
* **Zafer & Hayatta Kalma Bonusları** *(Düşman imha edildiğinde eklenir)*:
  * Kalan her **Can** için: `+10 Puan`
  * Kalan her **Mermi** için: `+2 Puan`

> **Kalıcı Rekor Sistemi (`HIGHSCOR.DAT`):** Elde edilen en yüksek skor DOS dosya sistemi kesmeleri (`INT 21h`) kullanılarak diske kaydedilir. Program kapatılıp tekrar açıldığında mevcut rekor otomatik yüklenir ve üst panelde (`REKOR`) gösterilir.

---

## 🛠️ Kullanılan Teknolojiler ve Mimari

* **Dil:** 16-bit x86 (8086) Assembly (`.COM` çalıştırılabilir formatı, `ORG 100h`)
* **Geliştirme & Simülasyon Ortamı:** `emu8086` / `DOSBox`
* **Donanım & Kesme (Interrupt) Mimarisi:**
  * **Direct Video Memory (`0B800h`):** Yavaş BIOS ekran çizimi yerine doğrudan metin modu video belleğine yazma/okuma yapılarak sıfır gecikmeli harita ve varlık çizimi sağlanmıştır.
  * **DOS Kesmeleri (`INT 21h`):**
    * `AH = 06h`: Klavye tamponunu (buffer) anlık boşaltarak tuş gecikmesini (input lag) önleyen giriş kontrolü.
    * `AH = 3Ch / 3Dh / 3Fh / 40h / 3Eh`: `HIGHSCOR.DAT` dosyası üzerinden kalıcı yüksek skor okuma ve yazma işlemleri.
  * **BIOS Video Kesmeleri (`INT 10h`):** `80x25` 16 renkli metin modu kurulumu ve donanım imlecinin gizlenmesi.

---

## 🚀 Kurulum ve Çalıştırma

### 1. `emu8086` ile Çalıştırma
1. `tank_battle.asm` dosyasını **emu8086** ile açın.
2. Üst menüden **Emulate** butonuna tıklayın.
3. Açılan emülatör penceresinde **step delay (ms)** değerini **`0`** yapın.
4. **Run** butonuna basın *(Daha yüksek FPS için arka plandaki kod/register penceresini simge durumuna küçültmeniz önerilir)*.

### 2. `DOSBox` ile Çalıştırma (Tam Performans)
1. `emu8086` üzerinden kodu **Compile** ederek `tank.com` dosyasını oluşturun.
2. DOSBox'ı açıp dosyanın bulunduğu klasörü bağlayın:
   ```bat
   mount c c:\klasor_yolu
   c:
   tank.com
