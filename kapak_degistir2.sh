#!/data/data/com.termux/files/usr/bin/bash

# ─── OTO-GÜNCELLEME ────────────────────────────────────────────────────────
SCRIPT_URL="https://raw.githubusercontent.com/semih155/KapakDegistirici/main/kapak_degistir2.sh"
SCRIPT_PATH="$HOME/kapak_degistir2.sh"
VERSION="2.1"

oto_guncelle() {
  echo -e "\033[1;36m  🔄 Güncelleme kontrol ediliyor...\033[0m"
  local tmp="/tmp/kapak_update_$$"
  if curl -fsSL "$SCRIPT_URL" -o "$tmp" 2>/dev/null; then
    local yeni_versiyon
    yeni_versiyon=$(grep '^VERSION=' "$tmp" | cut -d'"' -f2)
    if [ -n "$yeni_versiyon" ] && [ "$yeni_versiyon" != "$VERSION" ]; then
      echo -e "\033[1;32m  ✔ Yeni versiyon bulundu: v$yeni_versiyon (mevcut: v$VERSION)\033[0m"
      echo -e "\033[1;33m  Güncelleniyor...\033[0m"
      mv "$tmp" "$SCRIPT_PATH"
      chmod +x "$SCRIPT_PATH"
      echo -e "\033[1;32m  ✔ Güncelleme tamamlandı! Script yeniden başlatılıyor...\033[0m"
      sleep 1
      exec bash "$SCRIPT_PATH"
      exit 0
    else
      echo -e "\033[1;32m  ✔ Script güncel (v$VERSION)\033[0m"
      rm -f "$tmp"
    fi
  else
    echo -e "\033[1;33m  ⚠ Güncelleme kontrol edilemedi (internet yok?)\033[0m"
    rm -f "$tmp"
  fi
  sleep 1
}

# İlk kurulumda script'i home'a kaydet
if [ "$SCRIPT_PATH" != "$(realpath "$0" 2>/dev/null)" ] && [ ! -f "$SCRIPT_PATH" ]; then
  cp "$0" "$SCRIPT_PATH"
  chmod +x "$SCRIPT_PATH"
fi

oto_guncelle

# ─── RENKLER ───────────────────────────────────────────────────────────────
R='\033[1;31m' G='\033[1;32m' Y='\033[1;33m' B='\033[1;34m'
M='\033[1;35m' C='\033[1;36m' W='\033[1;37m' N='\033[0m'

# ─── HAFIZA DOSYALARI ──────────────────────────────────────────────────────
CONFIG_DIR="$HOME/.kapak_config"
MEMORY_FILE="$CONFIG_DIR/islenmis.txt"
LAST_DIR_FILE="$CONFIG_DIR/son_dizin.txt"
LAST_KAPAK_FILE="$CONFIG_DIR/son_kapak.txt"
mkdir -p "$CONFIG_DIR"
touch "$MEMORY_FILE" 2>/dev/null

# ─── BANNER ────────────────────────────────────────────────────────────────
banner() {
  clear
  echo -e "${M}╔══════════════════════════════════════════════════════╗${N}"
  echo -e "${M}║${C}  🎬  KAPAK DEĞİŞTİRİCİ  v${VERSION}  —  by TurboShared  ${M}║${N}"
  echo -e "${M}╚══════════════════════════════════════════════════════╝${N}"
  echo ""
}

# ─── DİZİN SEÇ ─────────────────────────────────────────────────────────────
sec_dizin() {
  local son=""
  [ -f "$LAST_DIR_FILE" ] && son=$(cat "$LAST_DIR_FILE")

  banner
  echo -e "${Y}📁 VİDEO DİZİNİ${N}"
  echo -e "${W}─────────────────────────────────────────────${N}"
  if [ -n "$son" ]; then
    echo -e "  Son kullanılan: ${G}$son${N}"
    echo -e "  ${C}[Enter]${N} = aynı dizini kullan"
  fi
  echo -ne "\n  Dizin yolu: "
  read -r girdi

  if [ -z "$girdi" ] && [ -n "$son" ]; then
    VIDEO_DIR="$son"
    echo -e "  ${G}✔ Önceki dizin kullanılıyor: $son${N}"
  elif [ -n "$girdi" ]; then
    VIDEO_DIR="${girdi%/}"
    echo "$VIDEO_DIR" > "$LAST_DIR_FILE"
  else
    echo -e "${R}  ✘ Dizin girilmedi!${N}"
    sleep 1; return 1
  fi

  if [ ! -d "$VIDEO_DIR" ]; then
    echo -e "${R}  ✘ Dizin bulunamadı: $VIDEO_DIR${N}"
    sleep 1; return 1
  fi
  return 0
}

# ─── KAPAK RESMİ SEÇ ───────────────────────────────────────────────────────
sec_kapak() {
  local son_kapak=""
  [ -f "$LAST_KAPAK_FILE" ] && son_kapak=$(cat "$LAST_KAPAK_FILE")

  banner
  echo -e "${Y}🖼️  KAPAK RESMİ KAYNAĞI${N}"
  echo -e "${W}─────────────────────────────────────────────${N}"
  echo -e "  ${C}1)${N} Dizindeki ilk .jpg/.png'yi kullan"
  echo -e "  ${C}2)${N} Manuel kapak yolu gir"
  if [ -n "$son_kapak" ]; then
    echo -e "  ${C}3)${N} Son kullanılan kapağı tekrar kullan"
    echo -e "      ${G}$son_kapak${N}"
  fi
  echo -ne "\n  Seçim [1-3]: "
  read -r secim

  case "$secim" in
    1)
      KAPAK_MODU="dizinden"
      KAPAK_DOSYA=""
      echo -e "  ${G}✔ Her video için dizindeki ilk görsel kullanılacak${N}"
      ;;
    2)
      echo -ne "  Kapak dosya yolu: "
      read -r KAPAK_DOSYA
      if [ ! -f "$KAPAK_DOSYA" ]; then
        echo -e "${R}  ✘ Dosya bulunamadı!${N}"; sleep 1; return 1
      fi
      echo "$KAPAK_DOSYA" > "$LAST_KAPAK_FILE"
      KAPAK_MODU="manuel"
      ;;
    3)
      if [ -n "$son_kapak" ] && [ -f "$son_kapak" ]; then
        KAPAK_DOSYA="$son_kapak"
        KAPAK_MODU="manuel"
        echo -e "  ${G}✔ Son kapak kullanılıyor${N}"
      else
        echo -e "${R}  ✘ Son kapak dosyası mevcut değil!${N}"; sleep 1; return 1
      fi
      ;;
    *)
      echo -e "${R}  ✘ Geçersiz seçim!${N}"; sleep 1; return 1
      ;;
  esac
  sleep 0.5; return 0
}

# ─── PAYLAŞIM UYGULAMASI SEÇ ───────────────────────────────────────────────
sec_uygulama() {
  banner
  echo -e "${Y}📲 İŞLEM SONRASI PAYLAŞIM${N}"
  echo -e "${W}─────────────────────────────────────────────${N}"
  echo -e "  ${C}1)${N} 📁  Sadece kaydet (paylaşma)"
  echo -e "  ${C}2)${N} 💬  Telegram"
  echo -e "  ${C}3)${N} 🟢  WhatsApp"
  echo -e "  ${C}4)${N} 👻  Snapchat"
  echo -e "  ${C}5)${N} 📧  Gmail"
  echo -e "  ${C}6)${N} 🔗  Sistem paylaşım menüsü (genel)"
  echo -ne "\n  Seçim [1-6]: "
  read -r PAYLASIM_SECIM

  case "$PAYLASIM_SECIM" in
    1) PAYLASIM_APP="none" ;;
    2) PAYLASIM_APP="org.telegram.messenger" ;;
    3) PAYLASIM_APP="com.whatsapp" ;;
    4) PAYLASIM_APP="com.snapchat.android" ;;
    5) PAYLASIM_APP="com.google.android.gm" ;;
    6) PAYLASIM_APP="share" ;;
    *) PAYLASIM_APP="none" ;;
  esac
  sleep 0.3
}

# ─── PAYLAŞIM ──────────────────────────────────────────────────────────────
paylasim() {
  local dosya="$1"
  if [ "$PAYLASIM_APP" = "share" ]; then
    am start -a android.intent.action.SEND \
      -t "video/*" \
      --eu android.intent.extra.STREAM "file://$dosya" \
      --grant-read-uri-permission 2>/dev/null
  elif [ -n "$PAYLASIM_APP" ] && [ "$PAYLASIM_APP" != "none" ]; then
    am start -a android.intent.action.SEND \
      -t "video/*" \
      --eu android.intent.extra.STREAM "file://$dosya" \
      --grant-read-uri-permission \
      -p "$PAYLASIM_APP" 2>/dev/null
  fi
}

# ─── VİDEOYU İŞLE ──────────────────────────────────────────────────────────
isle_video() {
  local video="$1"
  local kapak="$2"
  local dosya_adi
  dosya_adi=$(basename "$video")
  local ext="${video##*.}"
  local cikti="/tmp/kapak_gecici_$$_${dosya_adi}"

  # Hafızada var mı?
  if grep -qF "$video" "$MEMORY_FILE" 2>/dev/null; then
    echo -e "  ${Y}⏭  Atlandı (zaten işlendi):${N} $dosya_adi"
    return 0
  fi

  echo -ne "  ${C}🔄 İşleniyor:${N} $dosya_adi ... "

  # Format bayrağı
  local fmt_flag=""
  case "${ext,,}" in
    mp4)           fmt_flag="-f mp4 -movflags +faststart" ;;
    mkv)           fmt_flag="-f matroska" ;;
    mov)           fmt_flag="-f mov" ;;
    avi)           fmt_flag="-f avi" ;;
    webm)          fmt_flag="-f webm" ;;
  esac

  # MKV için kapak ekleme yöntemi farklı
  if [ "${ext,,}" = "mkv" ]; then
    ffmpeg -y -loglevel error \
      -i "$video" \
      -attach "$kapak" \
      -metadata:s:t mimetype="image/jpeg" \
      -c copy \
      -f matroska \
      "$cikti" 2>/tmp/ffmpeg_err_$$
  else
    ffmpeg -y -loglevel error \
      -i "$video" \
      -i "$kapak" \
      -map 0 \
      -map 1 \
      -c copy \
      -disposition:v:1 attached_pic \
      $fmt_flag \
      "$cikti" 2>/tmp/ffmpeg_err_$$
  fi

  if [ $? -eq 0 ] && [ -s "$cikti" ]; then
    mv "$cikti" "$video"
    echo "$video" >> "$MEMORY_FILE"
    echo -e "${G}✔ Tamam${N}"
    if [ "$PAYLASIM_APP" != "none" ] && [ -n "$PAYLASIM_APP" ]; then
      paylasim "$video"
    fi
  else
    rm -f "$cikti"
    echo -e "${R}✘ HATA${N}"
    echo -e "    ${R}$(cat /tmp/ffmpeg_err_$$ | tail -1)${N}"
  fi
  rm -f /tmp/ffmpeg_err_$$
}

# ─── ANA İŞLEM ─────────────────────────────────────────────────────────────
islem_baslat() {
  banner
  echo -e "${Y}🚀 İŞLEM BAŞLIYOR${N}"
  echo -e "${W}  Dizin  : ${G}$VIDEO_DIR${N}"
  echo -e "${W}  Kapak  : ${G}${KAPAK_DOSYA:-dizindeki ilk görsel}${N}"
  echo -e "${W}─────────────────────────────────────────────${N}\n"

  local sayac=0
  local atlanan=0

  while IFS= read -r -d '' video; do
    local kapak="$KAPAK_DOSYA"
    if [ "$KAPAK_MODU" = "dizinden" ]; then
      local video_klasor
      video_klasor=$(dirname "$video")
      kapak=$(find "$video_klasor" -maxdepth 1 \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | head -1)
      if [ -z "$kapak" ]; then
        echo -e "  ${Y}⚠  Kapak bulunamadı, atlandı:${N} $(basename "$video")"
        ((atlanan++))
        continue
      fi
    fi
    isle_video "$video" "$kapak"
    ((sayac++))
  done < <(find "$VIDEO_DIR" -maxdepth 2 \
    \( -iname "*.mp4" -o -iname "*.mkv" -o -iname "*.mov" \
       -o -iname "*.avi" -o -iname "*.webm" \) -print0 2>/dev/null)

  echo ""
  echo -e "${W}─────────────────────────────────────────────${N}"
  echo -e "${G}  ✅ Tamamlanan : $sayac${N}"
  echo -e "${Y}  ⏭  Atlanan    : $atlanan${N}"
  echo ""
  echo -ne "  ${C}[Enter]${N} ile çık... "
  read -r
}

# ─── HAFIZAYI TEMİZLE ──────────────────────────────────────────────────────
hafizayi_temizle() {
  banner
  echo -e "${R}  ⚠  Hafıza temizlenecek! Emin misin? (e/H): ${N}"
  read -r onay
  if [ "${onay,,}" = "e" ]; then
    > "$MEMORY_FILE"
    echo -e "${G}  ✔ Hafıza temizlendi!${N}"
  else
    echo -e "${Y}  İptal edildi.${N}"
  fi
  sleep 1
}

# ─── ANA MENÜ ──────────────────────────────────────────────────────────────
ana_menu() {
  while true; do
    banner
    local hafiza_sayisi
    hafiza_sayisi=$(wc -l < "$MEMORY_FILE" 2>/dev/null || echo 0)

    echo -e "${Y}📋 ANA MENÜ${N}"
    echo -e "${W}─────────────────────────────────────────────${N}"
    echo -e "  ${C}1)${N} 🚀  Kapak değiştirmeye başla"
    echo -e "  ${C}2)${N} 🗑️   Hafızayı temizle  ${Y}(${hafiza_sayisi} kayıt)${N}"
    echo -e "  ${C}3)${N} 📋  İşlenmiş videoları listele"
    echo -e "  ${C}4)${N} 🔄  Güncellemeyi kontrol et"
    echo -e "  ${C}5)${N} ❌  Çıkış"
    echo -e "${W}─────────────────────────────────────────────${N}"
    echo -ne "\n  Seçim [1-5]: "
    read -r secim

    case "$secim" in
      1)
        sec_dizin || continue
        sec_kapak || continue
        sec_uygulama
        islem_baslat
        ;;
      2)
        hafizayi_temizle
        ;;
      3)
        banner
        hafiza_sayisi=$(wc -l < "$MEMORY_FILE" 2>/dev/null || echo 0)
        echo -e "${Y}📋 İŞLENMİŞ VİDEOLAR (${hafiza_sayisi} adet)${N}"
        echo -e "${W}─────────────────────────────────────────────${N}"
        if [ "$hafiza_sayisi" -eq 0 ]; then
          echo -e "  ${Y}Henüz işlenmiş video yok.${N}"
        else
          while IFS= read -r line; do
            echo -e "  ${G}✔${N} $line"
          done < "$MEMORY_FILE"
        fi
        echo ""
        echo -ne "  ${C}[Enter]${N} ile geri dön... "
        read -r
        ;;
      4)
        oto_guncelle
        ;;
      5)
        echo -e "\n${M}  👋 Görüşürüz kanka!${N}\n"
        exit 0
        ;;
      *)
        echo -e "${R}  Geçersiz seçim!${N}"; sleep 0.5
        ;;
    esac
  done
}

# ─── BAŞLAT ────────────────────────────────────────────────────────────────
ana_menu