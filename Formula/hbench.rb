class Hbench < Formula
  desc "Cross-language synthetic benchmark suite and Levenshtein explorer"
  homepage "https://github.com/hlangdev/hbench"
  url "https://github.com/hlangdev/hbench/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "b86f0950b120ee2bb75834cb184833ef42bda78c5e67f148ea1c87fead1ce50c"
  license "BSD-3-Clause"
  head "https://github.com/hlangdev/hbench.git", branch: "main"

  depends_on "hlangdev/hlang/h-lang" => :build

  on_linux do
    depends_on "gcc" => :build
  end

  resource "hllibs" do
    url "https://github.com/hlangdev/hllibs/archive/refs/tags/v0.5.0.tar.gz"
    sha256 "09340f11081546ea81580d25662274ab268dfc4afb4e63bffcbc117cff9e17ee"
  end

  def install
    hllibs_dir = buildpath/"vendor/hllibs"
    resource("hllibs").stage hllibs_dir

    h_lang = Formula["hlangdev/hlang/h-lang"]
    system "make", "build", "HLC=#{h_lang.opt_bin}/hlc", "HLLIBS_DIR=#{hllibs_dir}"

    bin.install "build/hlbench", "build/hlbench-gui"
    pkgshare.install "benchmarks"
    (share/"applications").install "assets/hlbench-gui.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/hbench.svg"

    if OS.mac?
      app_bundle = prefix/"hlbench-gui.app"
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
          <string>hlbench-gui</string>
          <key>CFBundleDisplayName</key>
          <string>hbench</string>
          <key>CFBundleIdentifier</key>
          <string>io.github.hlangdev.hbench</string>
          <key>CFBundleVersion</key>
          <string>0.3.0</string>
          <key>CFBundleShortVersionString</key>
          <string>0.3.0</string>
          <key>CFBundleExecutable</key>
          <string>hlbench-gui</string>
          <key>CFBundlePackageType</key>
          <string>APPL</string>
          <key>LSApplicationCategoryType</key>
          <string>public.app-category.developer-tools</string>
          <key>NSHighResolutionCapable</key>
          <true/>
        </dict>
        </plist>
      XML

      launcher = macos_dir/"hlbench-gui"
      launcher.write <<~SH
        #!/bin/sh
        exec "#{opt_bin}/hlbench-gui" "$@"
      SH
      chmod 0755, launcher
      cp "assets/hbench.svg", resources_dir/"hbench.svg"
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

        exec_path = "#{opt_bin}/hlbench-gui"
        desktop = (share/"applications/hlbench-gui.desktop").read
        desktop = if desktop.match?(/^TryExec=/)
          desktop.gsub(/^TryExec=.*$/) { "TryExec=#{exec_path}" }
                 .gsub(/^Exec=.*$/) { "Exec=#{exec_path}" }
        else
          desktop.gsub(/^Exec=.*$/) { "TryExec=#{exec_path}\nExec=#{exec_path}" }
        end
        (apps_dir/"hlbench-gui.desktop").write(desktop)
        cp share/"icons/hicolor/scalable/apps/hbench.svg", icons_dir/"hbench.svg"

        quiet_system "update-desktop-database", apps_dir.to_s if which("update-desktop-database")
        quiet_system "gtk-update-icon-cache", "-f", "-t", icon_theme_dir.to_s if which("gtk-update-icon-cache")
      rescue SystemCallError, ArgumentError => e
        opoo "Could not register hlbench-gui desktop launcher#{data_home ? " in #{data_home}" : ""}: #{e.message}"
      end
    elsif OS.mac?
      begin
        apps_dir = Pathname.new("#{Dir.home}/Applications")
        apps_dir.mkpath
        target = apps_dir/"hlbench-gui.app"
        target.delete if target.symlink?
        ln_s opt_prefix/"hlbench-gui.app", target unless target.exist?
      rescue SystemCallError, ArgumentError => e
        opoo "Could not link #{opt_prefix}/hlbench-gui.app into ~/Applications: #{e.message}"
      end
    end
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      If the macOS app bundle was not linked automatically into ~/Applications, run:
        mkdir -p ~/Applications
        ln -sfn #{opt_prefix}/hlbench-gui.app ~/Applications/hlbench-gui.app
    EOS
  end

  test do
    assert_match "hlbench", shell_output("#{bin}/hlbench --version")
    assert_match "hlbench-gui", shell_output("#{bin}/hlbench-gui --version")
    assert_match "01_sieve", shell_output("#{bin}/hlbench list")
    system bin/"hlbench-gui", "--headless", testpath/"out.ppm"
    assert_predicate testpath/"out.ppm", :exist?
    assert_predicate testpath/"out.ppm", :size?
  end
end
