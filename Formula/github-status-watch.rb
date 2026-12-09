class GithubStatusWatch < Formula
  desc "Menu bar app that reports GitHub service status"
  homepage "https://github.com/8AE/github-status-watch"
  url "https://github.com/8AE/github-status-watch/releases/download/v1.1.0/github-status-watch-1.1.0.tar.gz"
  sha256 "a2388504b3796f7a8cd4813a4b53a636c96b16187643f619f09aa6427d8713e3"

  bottle do
    root_url "https://github.com/8AE/github-status-watch/releases/download/v1.1.0"
    sha256 cellar: :any_skip_relocation, all: "3ce1a7f6bf33cc61d3ddea18337c5dd5a3210c0839d073a663cb845586ec0d83"
  end

  depends_on macos: :ventura
  uses_from_macos "swift" => :build

  def install
    # Homebrew already sandboxes the build. macOS cannot nest SwiftPM's sandbox.
    swift_args = ["--disable-sandbox"]
    swift_args += %w[--arch arm64 --arch x86_64] if build.bottle?
    inreplace "script/build_and_run.sh", "swift build --configuration", "swift build #{swift_args.join(" ")} --configuration"
    system "./script/build_and_run.sh", "--package"
    libexec.install "dist/GitHub Status Watch.app"
    (bin/"github-status-watch").write <<~SH
      #!/bin/sh
      launcher=$0
      while [ -L "$launcher" ]; do
        target=$(/usr/bin/readlink "$launcher") || exit 1
        case "$target" in
          /*) launcher=$target ;;
          *) launcher="$(/usr/bin/dirname "$launcher")/$target" ;;
        esac
      done
      exec /usr/bin/open "$(/usr/bin/dirname "$launcher")/../libexec/GitHub Status Watch.app"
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
