class Shade < Formula
  desc "Fast native terminal emulator written in H"
  homepage "https://github.com/buntatoes/shade"
  url "https://github.com/buntatoes/shade/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "f51e4ab8228dd86dd79e43eb1084aff0beb195ef601d4eccc0061d0403b0a81e"
  license "PolyForm-Noncommercial-1.0.0"
  head "https://github.com/buntatoes/shade.git", branch: "main"

  depends_on "buntatoes/tap/h-lang" => :build
  depends_on "gcc" => :build
  depends_on "freetype"
  depends_on "libx11"
  depends_on :linux

  resource "hllibs" do
    url "https://github.com/buntatoes/hllibs/archive/refs/tags/v0.4.2.tar.gz"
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
    h_lang = Formula["buntatoes/tap/h-lang"]
    system h_lang.opt_bin/"hlc", "build", "--offline", "-O2", "-o", "build/shade"
    bin.install "build/shade"
    (share/"applications").install "assets/shade.desktop"
    (share/"icons/hicolor/scalable/apps").install "assets/shade.svg"
  end

  test do
    assert_match "shade ", shell_output("#{bin}/shade --version")
    assert_match "shade smoke-test:", shell_output("#{bin}/shade --smoke-test")
  end
end
