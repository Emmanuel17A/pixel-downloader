import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Gtk, Adw

class QualityDialog(Adw.Window):
    def __init__(self, parent, url, info, on_confirm):
        super().__init__()
        self.set_transient_for(parent)
        self.set_modal(True)
        self.set_title("Choose Quality")
        self.set_default_size(460, 400)
        self.url = url
        self.info = info
        self.formats = info.get("formats", [])
        self.on_confirm = on_confirm
        self._build_ui()

    def _build_ui(self):
        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        self.set_content(root)

        # Header
        header = Adw.HeaderBar()
        header.set_title_widget(Adw.WindowTitle(
            title="Choose Quality",
            subtitle=self.info.get("title", "")[:50]
        ))
        cancel_btn = Gtk.Button(label="Cancel")
        cancel_btn.connect("clicked", lambda _: self.close())
        header.pack_start(cancel_btn)
        root.append(header)

        # Content
        content = Gtk.Box(
            orientation=Gtk.Orientation.VERTICAL, spacing=12
        )
        content.set_margin_start(16)
        content.set_margin_end(16)
        content.set_margin_top(12)
        content.set_margin_bottom(12)

        # Video info
        info_group = Adw.PreferencesGroup()

        title_row = Adw.ActionRow()
        title_row.set_title(self.info.get("title", "Unknown"))
        dur = self.info.get("duration", 0)
        mins, secs = divmod(int(dur), 60)
        title_row.set_subtitle(
            f"By {self.info.get('uploader','Unknown')} • {mins}:{secs:02d}"
        )
        title_row.add_prefix(
            Gtk.Image.new_from_icon_name("video-x-generic-symbolic")
        )
        info_group.add(title_row)
        content.append(info_group)

        # Quality selection
        quality_group = Adw.PreferencesGroup(title="Select Quality")

        self.format_row = Adw.ComboRow(title="Quality")
        self.format_model = Gtk.StringList()
        self.format_model.append("🏆  Best Quality (Auto)")

        for fmt in self.formats:
            label = f"📹  {fmt['label']} — {fmt['ext'].upper()}"
            if fmt.get("filesize"):
                mb = fmt["filesize"] / 1024 / 1024
                label += f"  ({mb:.1f} MB)"
            self.format_model.append(label)

        self.format_row.set_model(self.format_model)
        self.format_row.set_selected(0)
        quality_group.add(self.format_row)

        # Audio only toggle
        self.audio_row = Adw.SwitchRow(title="Audio Only (MP3)")
        self.audio_row.set_subtitle("Extract audio as MP3 at 192kbps")
        quality_group.add(self.audio_row)

        content.append(quality_group)

        # Download button
        download_btn = Gtk.Button(label="Start Download")
        download_btn.add_css_class("suggested-action")
        download_btn.add_css_class("pill")
        download_btn.set_margin_top(8)
        download_btn.connect("clicked", self._on_download)
        content.append(download_btn)

        root.append(content)

    def _on_download(self, btn):
        audio_only = self.audio_row.get_active()
        format_id = None
        idx = self.format_row.get_selected()
        if idx > 0 and idx - 1 < len(self.formats):
            format_id = self.formats[idx - 1]["format_id"]
        self.on_confirm(self.url, format_id, audio_only)
        self.close()
