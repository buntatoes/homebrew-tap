class DoomH < Formula
  desc "Clean-room 2.5D WAD/BSP first-person engine written in H"
  homepage "https://github.com/buntatoes/doom-h"
  license "PolyForm-Noncommercial-1.0.0"
  head "https://github.com/buntatoes/doom-h.git", branch: "main"

  depends_on "hlangdev/hlang/h-lang" => :build

  on_linux do
    depends_on "gcc" => :build
  end

  resource "hllibs" do
    url "https://github.com/hlangdev/hllibs.git", branch: "main"
  end

  def install
    hllibs_dir = buildpath/"vendor/hllibs"
    resource("hllibs").stage hllibs_dir

    inreplace "h.toml", "../hllibs/", "#{hllibs_dir}/"
    rm "h.lock" if File.exist?("h.lock")

    mkdir_p "build"
    h_lang = Formula["hlangdev/hlang/h-lang"]
    system h_lang.opt_bin/"hlc", "build", "--offline", "-O2", "-I", "src", "-o", "build/doom-h"

    bin.install "build/doom-h"
    (share/"applications").install "assets/doom-h.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/doom-h.svg"

    if OS.mac?
      app_bundle = prefix/"doom-h.app"
      macos_dir = app_bundle/"Contents/MacOS"
      resources_dir = app_bundle/"Contents/Resources"
      macos_dir.mkpath
      resources_dir.mkpath

      (app_bundle/"Contents/Info.plist").write <<~XML
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>CFBundleName</key>
          <string>doom-h</string>
          <key>CFBundleDisplayName</key>
          <string>doom-h</string>
          <key>CFBundleIdentifier</key>
          <string>io.github.buntatoes.doom-h</string>
          <key>CFBundleVersion</key>
          <string>0.1.0</string>
          <key>CFBundleShortVersionString</key>
          <string>0.1.0</string>
          <key>CFBundleExecutable</key>
          <string>doom-h</string>
          <key>CFBundlePackageType</key>
          <string>APPL</string>
          <key>LSApplicationCategoryType</key>
          <string>public.app-category.action-games</string>
          <key>NSHighResolutionCapable</key>
          <true/>
        </dict>
        </plist>
      XML

      launcher = macos_dir/"doom-h"
      launcher.write <<~SH
        #!/bin/sh
        exec "#{opt_bin}/doom-h" "$@"
      SH
      chmod 0755, launcher
      cp "assets/doom-h.svg", resources_dir/"doom-h.svg"
    end
  end

  def post_install
    if OS.linux?
      data_home = nil
      begin
        xdg_data_home = ENV.fetch("XDG_DATA_HOME", "#{Dir.home}/.local/share")
        xdg_data_home = "#{Dir.home}/.local/share" if xdg_data_home.empty?
        data_home = Pathname.new(xdg_data_home)
        apps_dir = data_home/"applications"
        icon_theme_dir = data_home/"icons/hicolor"
        icons_dir = icon_theme_dir/"scalable/apps"

        apps_dir.mkpath
        icons_dir.mkpath

        exec_path = "#{opt_bin}/doom-h"
        desktop = (share/"applications/doom-h.desktop").read
        desktop = if desktop.match?(/^TryExec=/)
          desktop.gsub(/^TryExec=.*$/) { "TryExec=#{exec_path}" }
                 .gsub(/^Exec=.*$/) { "Exec=#{exec_path}" }
        else
          desktop.gsub(/^Exec=.*$/) { "TryExec=#{exec_path}\nExec=#{exec_path}" }
        end
        (apps_dir/"doom-h.desktop").write(desktop)
        cp share/"icons/hicolor/scalable/apps/doom-h.svg", icons_dir/"doom-h.svg"

        quiet_system "update-desktop-database", apps_dir.to_s if which("update-desktop-database")
        quiet_system "gtk-update-icon-cache", "-f", "-t", icon_theme_dir.to_s if which("gtk-update-icon-cache")
      rescue SystemCallError, ArgumentError => e
        opoo "Could not register doom-h desktop launcher#{data_home ? " in #{data_home}" : ""}: #{e.message}"
      end
    elsif OS.mac?
      begin
        apps_dir = Pathname.new("#{Dir.home}/Applications")
        apps_dir.mkpath
        target = apps_dir/"doom-h.app"
        target.delete if target.symlink?
        ln_s opt_prefix/"doom-h.app", target unless target.exist?
      rescue SystemCallError, ArgumentError => e
        opoo "Could not link #{opt_prefix}/doom-h.app into ~/Applications: #{e.message}"
      end
    end
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      If the macOS app bundle was not linked automatically into ~/Applications, run:
        mkdir -p ~/Applications
        ln -sfn #{opt_prefix}/doom-h.app ~/Applications/doom-h.app
    EOS
  end

  test do
    assert_match "doom-h", shell_output("#{bin}/doom-h --version")
    output = shell_output("#{bin}/doom-h --demo --no-audio --headless-dump #{testpath}/frame.ppm --tics 1")
    assert_match "doom-h: dumped", output
    assert_predicate testpath/"frame.ppm", :exist?
    assert_predicate testpath/"frame.ppm", :size?
  end
end
