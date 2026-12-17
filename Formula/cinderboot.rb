class Cinderboot < Formula
  desc "Cross-platform bootable USB creator written in H"
  homepage "https://github.com/buntatoes/cinderboot"
  license any_of: ["PolyForm-Noncommercial-1.0.0", "PolyForm-Shield-1.0.0"]
  head "https://github.com/buntatoes/cinderboot.git", branch: "main"

  depends_on "buntatoes/tap/h-lang" => :build
  depends_on "gcc" => :build
  depends_on :linux

  def install
    h_lang = Formula["buntatoes/tap/h-lang"]
    mkdir_p ["build", "dist"]
    system ENV.cc, "-std=c11", "-O2", "-Wall", "-Wextra", "-c", "native/cb_os_linux.c", "-o", "build/cb_os_linux.o"
    system h_lang.opt_bin/"hlc", "build", "src/main.hln", "build/cb_os_linux.o", "-O2", "-o", "dist/cinderboot"

    bin.install "dist/cinderboot"
    (share/"applications").install "packaging/linux/cinderboot.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/icon.svg" => "cinderboot.svg"
    (share/"icons/hicolor/256x256/apps").install "assets/icon.png" => "cinderboot.png"
    (share/"polkit-1/actions").install "packaging/linux/com.buntatoes.cinderboot.policy"
  end

  test do
    assert_match "Cinderboot", shell_output("#{bin}/cinderboot --version")
  end
end
