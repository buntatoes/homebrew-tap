class HLang < Formula
  desc "H programming language compiler, runtime, and toolchain"
  homepage "https://github.com/buntatoes/h-lang"
  url "https://github.com/buntatoes/h-lang/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "7723f18a84c5165d831539ab1fd0dbd94671a5cc0bcbaf4174788b5ba5ab6446"
  license "Apache-2.0"
  head "https://github.com/buntatoes/h-lang.git", branch: "main"

  depends_on :linux
  depends_on "gcc"
  depends_on "llvm"

  def install
    llvm = Formula["llvm"]
    ENV.prepend_path "PATH", llvm.opt_bin
    ENV["CC"] = Formula["gcc"].opt_bin/"gcc-#{Formula["gcc"].any_installed_version.major}"

    system "./scripts/bootstrap.sh"
    system "./scripts/install.sh", "--prefix=#{prefix}", "--no-build"
  end

  test do
    (testpath/"hello.hln").write <<~EOS
      def main()
        puts("hello from H")
      end
    EOS
    system bin/"hlc", testpath/"hello.hln", "-o", testpath/"hello"
    assert_equal "hello from H\n", shell_output(testpath/"hello")
    assert_match "hlc", shell_output("#{bin}/hlc --version")
  end
end
