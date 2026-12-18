class Shade < Formula
  desc "Fast native terminal emulator written in H"
  homepage "https://github.com/buntatoes/shade"
  url "https://github.com/buntatoes/shade/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "92f06fbf876c5c84b9c3b76828390021166aa7f27d3f5ebb7a4716c31dcf9dba"
  license "PolyForm-Noncommercial-1.0.0"
  head "https://github.com/buntatoes/shade.git", branch: "main"

  depends_on "hlangdev/hlang/h-lang" => :build
  depends_on "gcc" => :build
  depends_on "freetype"
  depends_on "libx11"
  depends_on :linux

  resource "hllibs" do
    url "https://github.com/hlangdev/hllibs/archive/refs/tags/v0.4.2.tar.gz"
    sha256 "3f699c9f7bf8a0bd2901a75c5d501a137a69183aac341d652437eeb92e2edea2"
  end

  def install
    hllibs_dir = buildpath/"vendor/hllibs"
    resource("hllibs").stage hllibs_dir

    inreplace "h.toml",
              /^hlwin\s*=.*$/,
              "hlwin = \"#{hllibs_dir}/hlwin\""
    rm "h.lock" if File.exist?("h.lock")

    mkdir_p "build"
    h_lang = Formula["hlangdev/hlang/h-lang"]
    system h_lang.opt_bin/"hlc", "build", "--offline", "-O2", "-o", "build/shade"
    bin.install "build/shade"
    (share/"applications").install "assets/shade.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/shade.svg"
  end

  def post_install
    data_home = nil
    xdg_data_home = ENV.fetch("XDG_DATA_HOME", "#{Dir.home}/.local/share")
    xdg_data_home = "#{Dir.home}/.local/share" if xdg_data_home.empty?
    data_home = Pathname.new(xdg_data_home)
    apps_dir = data_home/"applications"
    icon_theme_dir = data_home/"icons/hicolor"
    icons_dir = icon_theme_dir/"scalable/apps"

    apps_dir.mkpath
    icons_dir.mkpath

    exec_path = "#{opt_bin}/shade"
    desktop = (share/"applications/shade.desktop").read
    desktop = if desktop.match?(/^TryExec=/)
      desktop.gsub(/^TryExec=.*$/) { "TryExec=#{exec_path}" }
             .gsub(/^Exec=.*$/) { "Exec=#{exec_path}" }
    else
      desktop.gsub(/^Exec=.*$/) { "TryExec=#{exec_path}\nExec=#{exec_path}" }
    end
    (apps_dir/"shade.desktop").write(desktop)
    cp share/"icons/hicolor/scalable/apps/shade.svg", icons_dir/"shade.svg"

    quiet_system "update-desktop-database", apps_dir.to_s if which("update-desktop-database")
    quiet_system "gtk-update-icon-cache", "-f", "-t", icon_theme_dir.to_s if which("gtk-update-icon-cache")
  rescue SystemCallError, ArgumentError => e
    opoo "Could not register Shade desktop launcher#{data_home ? " in #{data_home}" : ""}: #{e.message}"
  end

  test do
    assert_match "shade ", shell_output("#{bin}/shade --version")
    assert_match "shade smoke-test:", shell_output("#{bin}/shade --smoke-test")
  end
end
