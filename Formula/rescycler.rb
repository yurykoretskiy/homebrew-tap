class Rescycler < Formula
  desc "Arrange a portable monitor and cycle MacBook display resolutions"
  homepage "https://github.com/yurykoretskiy/rescycler"
  url "https://github.com/yurykoretskiy/rescycler/archive/refs/tags/v1.3.0-beta.2.tar.gz"
  version "1.3.0-beta.2"
  sha256 "4d27d7118b52006b0969da3e4efc124652f67bec2f4c3971b57a57e37da2fcf9"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma
  depends_on "displayplacer"

  resource "keyboard-shortcuts" do
    url "https://codeload.github.com/sindresorhus/KeyboardShortcuts/tar.gz/045cf174010beb335fa1d2567d18c057b8787165"
    sha256 "6823e674f71aa9ef7ca4a9ce703f98ed1c7c9b4786cc72ff80862c9024233fc8"
  end

  def install
    resource("keyboard-shortcuts").stage(buildpath/"Vendor/KeyboardShortcuts")
    ENV["DISPLAYPLACER_PREFIX"] = Formula["displayplacer"].opt_prefix
    # Homebrew already sandboxes the build. macOS rejects a nested SwiftPM sandbox.
    inreplace "scripts/build-app", "swift build -c", "swift build --disable-sandbox -c"
    ENV["CLANG_MODULE_CACHE_PATH"] = (buildpath/".module-cache").to_s
    system "./scripts/build-app"
    libexec.install ".build/ResCycler.app"
    (bin/"rescycler").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{opt_libexec}/ResCycler.app"
    SH
  end

  def caveats
    "Run rescycler to open the menu bar app. Quit it before upgrading."
  end

  test do
    app = libexec/"ResCycler.app"
    assert_path_exists app/"Contents/MacOS/ResCycler"
    bundle = app/"Contents/Resources/ResCycler_ResCycler.bundle"
    resource_dir = (bundle/"Contents/Resources").directory? ? bundle/"Contents/Resources" : bundle
    assert_predicate resource_dir/"displayplacer", :executable?
    assert_path_exists resource_dir/"MenuBarIcon.pdf"
    system "/usr/bin/codesign", "--verify", "--strict", app
  end
end
