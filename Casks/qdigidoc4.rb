cask "qdigidoc4" do
  version "4.11.2"
  sha256 "d81bf04826e7ba8be0043542a6584852420b657c0877eb55073c6f5d32404bff"

  url "https://github.com/open-eid/DigiDoc4-Client/releases/download/v#{version}/qdigidoc4_4.11.2.5444.zip"
  name "DigiDoc4 Client"
  desc "Estonian digital signature application (DigiDoc4)"
  homepage "https://github.com/open-eid/DigiDoc4-Client"

  depends_on macos: :sonoma

  app "qdigidoc4.app"

  zap trash: [
    "~/Library/Application Support/qdigidoc4",
    "~/Library/Caches/ee.ria.qdigidoc4",
    "~/Library/Preferences/ee.ria.qdigidoc4.plist",
    "~/Library/Saved Application State/ee.ria.qdigidoc4.savedState",
  ]
end
