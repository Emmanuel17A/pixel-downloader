#!/bin/bash
set -e

echo "=================================="
echo "  Pixel Downloader Installer"
echo "  by Pixel & Galaxy Lab"
echo "  v1.2.0"
echo "=================================="
echo ""

if ! command -v apt &> /dev/null; then
  echo "ERROR: Requires a Debian/Ubuntu/Kali-based system."
  exit 1
fi

if ! command -v python3 &> /dev/null; then
  echo "ERROR: Python3 is required."
  exit 1
fi

INSTALL_DIR="$HOME/.pixel-downloader/app"

echo "[1/6] Installing system dependencies..."
sudo apt install -y \
  python3-gi \
  python3-gi-cairo \
  gir1.2-gtk-4.0 \
  gir1.2-adw-1 \
  ffmpeg \
  libnotify-bin \
  git \
  2>/dev/null

echo "[2/6] Installing Python dependencies..."
pip3 install \
  aiohttp \
  aiofiles \
  yt-dlp \
  requests \
  flask \
  flask-cors \
  Pillow \
  --break-system-packages \
  --quiet

echo "[3/6] Downloading Pixel Downloader..."
if [ -d "$INSTALL_DIR" ]; then
  echo "Updating existing installation..."
  cd "$INSTALL_DIR" && git pull --quiet
else
  mkdir -p "$HOME/.pixel-downloader"
  git clone https://github.com/Emmanuel17A/pixel-downloader.git \
    "$INSTALL_DIR" --quiet
fi

echo "[4/6] Creating launcher..."
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/pixel-downloader" << LAUNCHER
#!/bin/bash
cd $INSTALL_DIR
exec python3 $INSTALL_DIR/main.py "\$@"
LAUNCHER
chmod +x "$HOME/.local/bin/pixel-downloader"

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
  export PATH="$HOME/.local/bin:$PATH"
fi

echo "[5/6] Adding to app menu..."
mkdir -p "$HOME/.local/share/applications"
mkdir -p "$HOME/.local/share/icons"

# Download icon
curl -sL "https://raw.githubusercontent.com/Emmanuel17A/pixel-downloader/main/assets/icons/pixel-downloader-icon.png" \
  -o "$HOME/.local/share/icons/pixel-downloader.png" 2>/dev/null || true

cat > "$HOME/.local/share/applications/pixel-downloader.desktop" << DESKTOP
[Desktop Entry]
Name=Pixel Downloader
GenericName=Download Manager
Comment=Fast download manager by Pixel & Galaxy Lab
Exec=$HOME/.local/bin/pixel-downloader
Icon=$HOME/.local/share/icons/pixel-downloader.png
Terminal=false
Type=Application
Categories=Network;FileTransfer;
Keywords=download;video;youtube;idm;
StartupNotify=true
DESKTOP

update-desktop-database "$HOME/.local/share/applications/" 2>/dev/null || true

echo "[6/6] Setting up autostart..."
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/pixel-downloader.desktop" << AUTOSTART
[Desktop Entry]
Name=Pixel Downloader
Exec=$HOME/.local/bin/pixel-downloader
Type=Application
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
AUTOSTART

echo ""
echo "=================================="
echo "  Installation Complete! v1.2.0"
echo "=================================="
echo ""
echo "  Run:        pixel-downloader"
echo "  App menu:   Search Pixel Downloader"
echo "  Auto-start: Enabled on login"
echo ""
echo "  Browser Extension:"
echo "  1. Open Chrome → chrome://extensions"
echo "  2. Enable Developer Mode"
echo "  3. Load unpacked:"
echo "     $INSTALL_DIR/extension"
echo "  4. Pin to toolbar"
echo ""
echo "  Enjoy! — Pixel & Galaxy Lab"
echo "=================================="
