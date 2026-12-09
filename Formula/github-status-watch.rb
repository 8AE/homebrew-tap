class GithubStatusWatch < Formula
  desc "Menu bar app that reports GitHub service status"
  homepage "https://github.com/8AE/github-status-watch"
  url "https://github.com/8AE/github-status-watch/releases/download/v1.0.0/github-status-watch-1.0.0.tar.gz"
  sha256 "c64a765e393328da30b3b0fafb9f1ecb7902068061fa08e50a19b9c8db5d9f42"

  depends_on macos: :ventura
  uses_from_macos "swift" => :build

  def install
    # Homebrew already sandboxes the build. macOS cannot nest SwiftPM's sandbox.
    inreplace "script/build_and_run.sh", "swift build --configuration", "swift build --disable-sandbox --configuration"
    system "./script/build_and_run.sh", "--package"
    libexec.install "dist/GitHub Status Watch.app"
    (bin/"github-status-watch").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{opt_libexec}/GitHub Status Watch.app"
    SH
    (bin/"github-status-watch").chmod 0755
  end

  test do
    app = libexec/"GitHub Status Watch.app"
    assert_predicate app/"Contents/MacOS/GHStatusWatch", :executable?
    assert_predicate app/"Contents/Resources/StatusMenuBar.pdf", :file?
    assert_predicate app/"Contents/Resources/AppIcon.icns", :file?
    system "/usr/bin/codesign", "--verify", "--strict", app
  end
end
