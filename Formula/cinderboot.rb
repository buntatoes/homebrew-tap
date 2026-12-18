class Cinderboot < Formula
  desc "Cross-platform bootable USB creator written in H"
  homepage "https://github.com/buntatoes/cinderboot"
  license any_of: ["PolyForm-Noncommercial-1.0.0", "PolyForm-Shield-1.0.0"]
  head "https://github.com/buntatoes/cinderboot.git", branch: "main"

  depends_on "hlangdev/hlang/h-lang" => :build
  depends_on "gcc" => :build
  depends_on :linux

  def install
    h_lang = Formula["hlangdev/hlang/h-lang"]
    mkdir_p ["build", "dist"]
    system ENV.cc, "-std=c11", "-O2", "-Wall", "-Wextra", "-c", "native/cb_os_linux.c", "-o", "build/cb_os_linux.o"
    system h_lang.opt_bin/"hlc", "build", "src/main.hln", "build/cb_os_linux.o", "-O2", "-o", "dist/cinderboot"

    bin.install "dist/cinderboot"
    (share/"applications").install "packaging/linux/cinderboot.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/icon.svg" => "cinderboot.svg"
    (share/"icons/hicolor/256x256/apps").install "assets/icon.png" => "cinderboot.png"
    (share/"polkit-1/actions").install "packaging/linux/com.buntatoes.cinderboot.policy"
  end

  def post_install
    data_home = nil
    xdg_data_home = ENV.fetch("XDG_DATA_HOME", "#{Dir.home}/.local/share")
    xdg_data_home = "#{Dir.home}/.local/share" if xdg_data_home.empty?
    data_home = Pathname.new(xdg_data_home)
    apps_dir = data_home/"applications"
    icon_theme_dir = data_home/"icons/hicolor"
    svg_dir = icon_theme_dir/"scalable/apps"
    png_dir = icon_theme_dir/"256x256/apps"

    apps_dir.mkpath
    svg_dir.mkpath
    png_dir.mkpath

    exec_path = "#{opt_bin}/cinderboot"
    desktop = (share/"applications/cinderboot.desktop").read
    desktop = if desktop.match?(/^TryExec=/)
      desktop.gsub(/^TryExec=.*$/) { "TryExec=#{exec_path}" }
             .gsub(/^Exec=.*$/) { "Exec=#{exec_path}" }
    else
      desktop.gsub(/^Exec=.*$/) { "TryExec=#{exec_path}\nExec=#{exec_path}" }
    end
    (apps_dir/"cinderboot.desktop").write(desktop)
    cp share/"icons/hicolor/scalable/apps/cinderboot.svg", svg_dir/"cinderboot.svg"
    cp share/"icons/hicolor/256x256/apps/cinderboot.png", png_dir/"cinderboot.png"

    quiet_system "update-desktop-database", apps_dir.to_s if which("update-desktop-database")
    quiet_system "gtk-update-icon-cache", "-f", "-t", icon_theme_dir.to_s if which("gtk-update-icon-cache")
  rescue SystemCallError, ArgumentError => e
    opoo "Could not register Cinderboot desktop launcher#{data_home ? " in #{data_home}" : ""}: #{e.message}"
  end

  test do
    assert_match "Cinderboot", shell_output("#{bin}/cinderboot --version")
  end
end
