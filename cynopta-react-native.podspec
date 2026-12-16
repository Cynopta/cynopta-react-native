require "json"
require "digest"
require "fileutils"
require "tmpdir"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

# The Cynopta iOS SDK this plugin uses: the CocoaPods zip of https://github.com/Cynopta/ios-sdk-dist's release,
# pinned by its SHA-256 (the one in that release's Cynopta.podspec). It is downloaded into ios/Frameworks/ on
# `pod install`, as Android's Gradle build pulls com.github.Cynopta:android-sdk-dist.
# CYNOPTA_IOS_SDK_PATH=<folder with the four .xcframework folders> uses local builds instead.
cynopta_ios_sdk_version = "1.0.32"
cynopta_ios_sdk_sha256 = "ab5a757b4c555d961274dc39d19f84371a8a0d84cdc8a08248ff1e567aa11435"
cynopta_frameworks = ["CynoptaKit", "CynoptaMetricsKit", "CynoptaReportKit", "CynoptaAppKit"]

frameworks_dir = File.join(__dir__, "ios", "Frameworks")
frameworks_marker = File.join(frameworks_dir, ".cynopta-sdk")
frameworks_present = lambda do |dir|
  cynopta_frameworks.all? { |name| File.directory?(File.join(dir, "#{name}.xcframework")) }
end
install_frameworks = lambda do |source, marker|
  FileUtils.rm_rf(frameworks_dir)
  FileUtils.mkdir_p(frameworks_dir)
  cynopta_frameworks.each do |name|
    # ditto keeps the frameworks' symlinks.
    unless system("ditto", File.join(source, "#{name}.xcframework"), File.join(frameworks_dir, "#{name}.xcframework"))
      raise Pod::Informative, "[Cynopta] Could not copy #{name}.xcframework into #{frameworks_dir}."
    end
  end
  File.write(frameworks_marker, marker)
end

local_sdk = ENV["CYNOPTA_IOS_SDK_PATH"].to_s.strip
if !local_sdk.empty?
  local_sdk = File.expand_path(local_sdk)
  unless frameworks_present.call(local_sdk)
    raise Pod::Informative, "[Cynopta] CYNOPTA_IOS_SDK_PATH (#{local_sdk}) must hold " \
                            "#{cynopta_frameworks.map { |name| "#{name}.xcframework" }.join(', ')}."
  end
  install_frameworks.call(local_sdk, "local #{local_sdk}")
else
  wanted = "#{cynopta_ios_sdk_version} #{cynopta_ios_sdk_sha256}"
  installed = File.exist?(frameworks_marker) ? File.read(frameworks_marker).strip : ""
  unless installed == wanted && frameworks_present.call(frameworks_dir)
    if cynopta_ios_sdk_sha256.empty?
      raise Pod::Informative, "[Cynopta] The Cynopta iOS SDK #{cynopta_ios_sdk_version} isn't published yet. " \
                              "Set CYNOPTA_IOS_SDK_PATH to a folder with its four .xcframework folders."
    end
    url = "https://github.com/Cynopta/ios-sdk-dist/releases/download/#{cynopta_ios_sdk_version}/" \
          "Cynopta-#{cynopta_ios_sdk_version}-cocoapods.zip"
    Dir.mktmpdir("cynopta-ios-sdk") do |tmp|
      zip = File.join(tmp, "cynopta.zip")
      unless system("curl", "-fsSL", "--retry", "3", "-o", zip, url)
        raise Pod::Informative, "[Cynopta] Could not download the Cynopta iOS SDK from #{url}."
      end
      actual = Digest::SHA256.file(zip).hexdigest
      unless actual == cynopta_ios_sdk_sha256
        raise Pod::Informative, "[Cynopta] #{url} has SHA-256 #{actual}, expected #{cynopta_ios_sdk_sha256}."
      end
      unpacked = File.join(tmp, "unpacked")
      unless system("ditto", "-x", "-k", zip, unpacked) && frameworks_present.call(unpacked)
        raise Pod::Informative, "[Cynopta] Could not unpack #{url}."
      end
      install_frameworks.call(unpacked, wanted)
    end
  end
end

# The iOS license: assets/cynopta.json in the React Native project (the root cynopta.json is Android's). It ships in
# CynoptaReactNative.bundle, where the SDK looks for it. A file whose "platform" says another platform (an Android
# license in assets/) isn't bundled: iOS could only get UNAUTHORIZED_LICENSE from it. Licenses without a "platform"
# (older downloads) are bundled with a warning. CYNOPTA_REQUIRE_LICENSE=1 makes a missing or wrong license an error.
license_dir = File.join(__dir__, "ios", "License")
license_copy = File.join(license_dir, "cynopta.json")
require_license = ENV["CYNOPTA_REQUIRE_LICENSE"].to_s.strip == "1"
license_problem = lambda do |message|
  raise Pod::Informative, message if require_license
  Pod::UI.warn message
end
# The folder above the Podfile's, if it is a JavaScript project.
project_root = begin
  root = Pod::Config.instance.installation_root.parent
  File.file?(File.join(root.to_s, "package.json")) ? root : nil
rescue StandardError
  nil
end
license_source = project_root && File.join(project_root.to_s, "assets", "cynopta.json")
license_where = license_source || "assets/cynopta.json (next to package.json)"
license_download = "Download cynopta.json for your iOS bundle ID from Cynopta's setup page, put it at #{license_where} " \
                   "and run pod install again. Until then every trust evaluation is UNAUTHORIZED_LICENSE."
license_platform = nil
if license_source && File.file?(license_source)
  license_platform = begin
    parsed = JSON.parse(File.read(license_source))
    parsed.is_a?(Hash) ? parsed["platform"].to_s.strip.downcase : ""
  rescue JSON::ParserError
    nil
  end
end
if license_platform.nil?
  FileUtils.rm_f(license_copy)
  if license_source && File.file?(license_source)
    license_problem.call("[Cynopta] #{license_source} isn't valid JSON. #{license_download}")
  else
    license_problem.call("[Cynopta] No iOS license at #{license_where}. #{license_download}")
  end
elsif !license_platform.empty? && license_platform != "ios"
  FileUtils.rm_f(license_copy)
  license_problem.call("[Cynopta] #{license_source} is a license for #{license_platform}, not iOS, so it isn't " \
                       "bundled. Keep the Android license in the project root, next to package.json. #{license_download}")
else
  if license_platform.empty?
    Pod::UI.warn "[Cynopta] #{license_source} doesn't say which platform it's for. It is bundled as the iOS " \
                 "license; if it's your Android license, move it to the project root and download the iOS one."
  end
  FileUtils.mkdir_p(license_dir)
  unless File.exist?(license_copy) && FileUtils.identical?(license_source, license_copy)
    FileUtils.cp(license_source, license_copy)
  end
end

Pod::Spec.new do |s|
  s.name         = "cynopta-react-native"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = "Proprietary"
  s.authors      = { "Cynopta" => "support@cynopta.com" }

  s.platforms    = { :ios => "13.0" }
  s.source       = { :git => "https://github.com/Cynopta/cynopta-react-native.git", :tag => "v#{s.version}" }

  s.source_files = "ios/*.{h,m,mm}"
  s.vendored_frameworks = cynopta_frameworks.map { |name| "ios/Frameworks/#{name}.xcframework" }
  # Declared even without a license, so the spec (and its checksum in Podfile.lock) is the same on every machine.
  s.resource_bundles = { "CynoptaReactNative" => ["ios/License/*.json"] }

  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(s)
  else
    s.dependency "React-Core"
  end
end
