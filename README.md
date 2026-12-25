# Oturum Paneli

**Açık olan tüm Claude Code oturumlarını ekranın köşesinden tek bakışta takip eden küçük bir macOS paneli.**

Aynı anda 5-10 terminalde Claude Code çalıştırınca hangisinin bittiğini, hangisinin soru sorduğunu, hangisinin context'i dolmak üzere olduğunu kaçırmak çok kolay. Oturum Paneli bunları macOS Denetim Merkezi'ne benzeyen bir modülde, her zaman üstte duracak şekilde gösteriyor.

![Oturum Paneli: açık ve koyu tema](screenshots/overview.png)

## Ne gösteriyor?

- **Her oturum için bir kapsül:** doluluğu context kullanımı (%), rengi durum.
  - 🔵 **Çalışıyor:** Claude bir iş yapıyor
  - 🟢 **Bitti / Soru var:** sıra sende (soru varsa kapsül yanıp söner)
  - 🟡 **Uyuyor:** 30 dakikadır dokunulmamış
  - 🔴 **Context %92'yi geçti:** kapsül kırmızıya döner, sıkıştırma ya da yeni oturum zamanı
- **Üstüne gelince** kapsüllerin altında proje adlarıyla bir liste açılıyor.
- **Bir oturuma tıklayınca** o oturumun Terminal sekmesi öne geliyor.
- **Claude limitleri:** 5 saatlik ve haftalık kullanım, ne zaman sıfırlanacağı; %90'ı geçen limit kırmızı yazılır.
- **Codex limitleri:** Codex CLI da kullanıyorsan son modeli, efor seviyesini ve limitlerini de gösteriyor.
- **Gizle / göster:** `⌃⌥O` kısayolu ya da menü çubuğundaki simge. Panel açıkken altta "Paneli gizle" düğmesi de var.
- **Sol ya da sağ köşe:** üstteki tutamaçtan sürükleyip bırak; panel en yakın üst köşeye oturur ve orada kalır (menü çubuğundan da seçilebilir).
- Açık / koyu tema sistemi takip ediyor; tüm masaüstlerinde ve tam ekranda görünür kalıyor.

| Açık tema | Koyu tema |
| --- | --- |
| ![Açık tema](screenshots/light.png) | ![Koyu tema](screenshots/dark.png) |

## Nasıl çalışıyor?

Tamamı tek bir HTML dosyası ([`index.html`](index.html)), sunucu ya da veritabanı yok. Claude masaüstü uygulamasında bir **artifact olarak yayınlanıp Mac uygulaması olarak kuruluyor**. Uygulama 2 saniyede bir şunları okuyor (salt okunur):

| Kaynak | Ne için |
| --- | --- |
| `~/.claude/sessions/*.json` | Claude Code'un açık oturum kayıtları: klasör, durum, pid |
| `ps -o pid=,tty=,lstart= -p …` | Hangi oturum hâlâ yaşıyor (pid + başlangıç zamanı) ve hangi Terminal sekmesinde |
| `~/.claude/session-widget/*.json` | Statusline'ın bıraktığı ctx yüzdesi ve limitler |
| `~/.codex/sessions/**/rollout*.jsonl` | (isteğe bağlı) Codex model, efor ve limitleri |

Context yüzdesi ve limitler oturum dosyalarında yok; Claude Code bunları yalnızca statusline komutuna veriyor. Bu yüzden küçük bir statusline parçası ([`statusline/session-widget.sh`](statusline/session-widget.sh)) her güncellemede bu veriyi panelin okuyacağı bir dosyaya yazıyor.

## Kurulum

**Gerekenler:** macOS, [Claude masaüstü uygulaması](https://claude.ai/download), Claude Code, `jq` (`brew install jq`).

1. **Repoyu indir**
   ```bash
   git clone https://github.com/Cankinali/oturum-paneli.git ~/oturum-paneli
   ```

2. **Statusline'ı bağla.** Statusline'ın yoksa `~/.claude/settings.json` dosyasına ekle:
   ```json
   "statusLine": { "type": "command", "command": "bash ~/oturum-paneli/statusline/example-statusline.sh" }
   ```
   Kendi statusline betiğin varsa, en başına şunu ekle:
   ```bash
   input=$(cat)
   echo "$input" | bash ~/oturum-paneli/statusline/session-widget.sh
   ```

3. **Paneli uygulama olarak kur.** Claude Code'a şunu söyle:
   > `~/oturum-paneli/index.html` dosyasını artifact olarak yayınla.

   Çıkan artifact'ı Claude masaüstü uygulamasında aç, **Uygulama olarak yükle**'ye bas ve istenen izinleri (tam erişim, üstte durma, kısayol, menü çubuğu) onayla. Kısayol ve menü çubuğu isteğe bağlı; vermezsen panel yine çalışır, sadece gizleme düğmesi çıkmaz. İzin ekranı da panelin kendisi gibi köşede açılır:

   ![İzin ekranı](screenshots/setup.png)

4. Bir oturuma tıklayınca Terminal sekmesinin öne gelmesi için ilk seferde macOS **Otomasyon > Terminal** izni ister.

## Denemek için (kurulum yapmadan)

Panel demo veriyle tarayıcıda da açılıyor; gerçek dosyalara dokunmaz:

```bash
cd oturum-paneli && python3 -m http.server 8000 --bind 127.0.0.1
# http://localhost:8000/index.html?demo
# http://localhost:8000/index.html?demo&theme=dark&open
# http://localhost:8000/index.html?demo=izin   (izin ekranı)
```

Ekran görüntüleri de bu demodan üretiliyor: `./docs/screenshots.sh`

## Ayarlar

`index.html` başındaki sabitler:

```js
const SLEEP_MIN = 30;   // biten oturum kaç dakika sonra "uyuyor" sayılır
const POLL_MS = 2000;   // yenileme aralığı
const HIDDEN_MS = 30000; // panel gizliyken yenileme aralığı
const CODEX_MS = 60000; // Codex kayıtlarının okunma aralığı
const FULL_CTX = 92;    // ctx bunu geçince kapsül kırmızı
const HOT_LIMIT = 90;   // 5h / 7d kullanımı bunu geçince yazı kırmızı
const KEY = "Control+Alt+O"; // gizle / göster kısayolu
```

## Notlar

- Terminal sekmesine atlama, macOS'un Terminal.app uygulamasıyla çalışır (iTerm2 vb. için `OPEN` AppleScript'ini uyarlaman gerekir).
- Panel hiçbir şey yazmaz, hiçbir yere veri göndermez; sadece yerel dosyaları okur.
- Arayüz Türkçe.

## English

**Oturum Paneli** ("Session Panel") is a tiny always-on-top macOS widget that shows every running Claude Code session at a glance: one capsule per session, filled by context usage and colored by status (working / your turn / asleep), plus Claude and Codex rate limits. Hover to see project names, click to jump to that session's Terminal tab. It's a single HTML file installed as a Claude desktop artifact app, reading `~/.claude/sessions` and a small statusline hook. Try it in a browser with `index.html?demo`.

## Lisans

[MIT](LICENSE)
