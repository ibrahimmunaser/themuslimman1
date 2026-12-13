#!/usr/bin/env ruby
# frozen_string_literal: true

# Adds the iOS home-screen widget extension (ios/SeerahWidgets) to
# Runner.xcodeproj, embeds it in the Runner app, and gives Runner the App
# Group it needs to share the widget text with the extension.
#
# Why this is a script and not committed Xcode project state: the extension
# is a second app bundle (com.themuslimman.seerah.SeerahWidgets) and the
# App Group must be on both bundle IDs' provisioning profiles. Adding them
# to the checked-in project.pbxproj unconditionally would break every
# ordinary build until that is set up — the same reason
# setup_screen_time_targets.rb is opt-in.
#
# Usage (from seerah_app/, on a Mac with the `xcodeproj` gem, which
# CocoaPods already installs):
#   ruby ios/scripts/setup_home_widgets.rb
#
# In CI it runs only when ENABLE_HOME_WIDGETS=1 (see codemagic.yaml).
# Idempotent: safe to run more than once.
#
# Before the first signed build, see IOS_HOME_WIDGETS_SETUP.md: register the
# App Group on both bundle IDs and add a provisioning profile for the widget.

require 'xcodeproj'

ROOT = File.expand_path('..', __dir__)
PROJECT_PATH = File.join(ROOT, 'Runner.xcodeproj')
BUNDLE_ID = 'com.themuslimman.seerah.SeerahWidgets'
APP_GROUP = 'group.com.themuslimman.seerah'
NAME = 'SeerahWidgets'
DEPLOYMENT_TARGET = '16.0'

project = Xcodeproj::Project.open(PROJECT_PATH)
main_target = project.targets.find { |t| t.name == 'Runner' }
raise "Could not find the 'Runner' target in #{PROJECT_PATH}" unless main_target

# ── 1. Runner needs the App Group too ──────────────────────────────────────
runner_entitlements = File.join(ROOT, 'Runner', 'Runner.entitlements')
text = File.read(runner_entitlements)
group_key = '<key>com.apple.security.application-groups</key>'
if text.include?(group_key)
  if text.include?("<string>#{APP_GROUP}</string>")
    puts 'Runner.entitlements: App Group already present.'
  else
    text.sub!(/(#{Regexp.escape(group_key)}\s*<array>)/, "\\1\n\t\t<string>#{APP_GROUP}</string>")
    File.write(runner_entitlements, text)
    puts 'Runner.entitlements: added the App Group to the existing list.'
  end
else
  block = "\t#{group_key}\n\t<array>\n\t\t<string>#{APP_GROUP}</string>\n\t</array>\n"
  text.sub!(%r{</dict>\s*</plist>\s*\z}, "#{block}</dict>\n</plist>\n")
  File.write(runner_entitlements, text)
  puts 'Runner.entitlements: added the App Group.'
end

# ── 2. The widget extension target ─────────────────────────────────────────
if project.targets.any? { |t| t.name == NAME }
  puts "#{NAME}: target already exists, skipping creation."
else
  puts "#{NAME}: creating widget extension target (#{BUNDLE_ID})…"

  debug_xcconfig = project.files.find { |f| f.path == 'Flutter/Debug.xcconfig' }
  release_xcconfig = project.files.find { |f| f.path == 'Flutter/Release.xcconfig' }
  raise 'Could not find Flutter/Debug.xcconfig or Flutter/Release.xcconfig' unless debug_xcconfig && release_xcconfig

  ext_target = project.new_target(:app_extension, NAME, :ios, DEPLOYMENT_TARGET)

  group = project.main_group.new_group(NAME, NAME)
  swift_ref = group.new_file("#{NAME}.swift")
  group.new_file('Info.plist')
  group.new_file("#{NAME}.entitlements")
  privacy_ref = group.new_file('PrivacyInfo.xcprivacy')
  ext_target.add_file_references([swift_ref])
  ext_target.add_resources([privacy_ref])

  %w[WidgetKit SwiftUI].each do |framework|
    frameworks_group = project.frameworks_group
    file_ref = frameworks_group.files.find { |f| f.path == "System/Library/Frameworks/#{framework}.framework" } ||
               frameworks_group.new_file("System/Library/Frameworks/#{framework}.framework", :sdk_root)
    ext_target.frameworks_build_phase.add_file_reference(file_ref)
  end

  ext_target.build_configurations.each do |bc|
    bc.base_configuration_reference = bc.name == 'Debug' ? debug_xcconfig : release_xcconfig
    bc.build_settings.merge!(
      'PRODUCT_BUNDLE_IDENTIFIER' => BUNDLE_ID,
      'PRODUCT_NAME' => '$(TARGET_NAME)',
      'INFOPLIST_FILE' => "#{NAME}/Info.plist",
      'CODE_SIGN_ENTITLEMENTS' => "#{NAME}/#{NAME}.entitlements",
      'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
      'GENERATE_INFOPLIST_FILE' => 'NO',
      'SWIFT_VERSION' => '5.0',
      'TARGETED_DEVICE_FAMILY' => '1,2',
      'IPHONEOS_DEPLOYMENT_TARGET' => DEPLOYMENT_TARGET,
      'SKIP_INSTALL' => 'YES',
      'LD_RUNPATH_SEARCH_PATHS' => [
        '$(inherited)',
        '@executable_path/Frameworks',
        '@executable_path/../../Frameworks',
      ],
      'CODE_SIGN_STYLE' => 'Manual'
    )
  end

  embed_phase = main_target.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' } ||
                main_target.new_copy_files_build_phase('Embed Foundation Extensions')
  embed_phase.symbol_dst_subfolder_spec = :plug_ins

  main_target.add_dependency(ext_target)
  embed_file = embed_phase.add_file_reference(ext_target.product_reference)
  embed_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

  puts "#{NAME}: done."
end

require_relative 'order_extension_embed'
order_extension_embed(project)

project.save
puts "\nSaved #{PROJECT_PATH}."
puts 'Next: register the App Group on both bundle IDs and create a provisioning ' \
     'profile for the widget (see IOS_HOME_WIDGETS_SETUP.md).'
