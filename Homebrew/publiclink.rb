cask "publiclink" do
  version "1.0.0"
  sha256 :no_check

  url "https://github.com/OWNER/publiclink/releases/download/v#{version}/PublicLink.dmg"
  name "PublicLink"
  desc "macOS menu bar app for uploading files to OVH S3 and getting public URLs"
  homepage "https://github.com/OWNER/publiclink"

  depends_on macos: ">= :sonoma"

  app "PublicLink.app"

  zap trash: [
    "~/Library/Preferences/com.publiclink.app.plist",
  ]
end
