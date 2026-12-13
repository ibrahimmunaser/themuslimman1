#!/usr/bin/env ruby
# frozen_string_literal: true

# Flutter's "Thin Binary" script and CocoaPods' embed script both treat
# Runner.app as their output. If "Embed Foundation Extensions" is listed
# after those scripts, Xcode sees a loop: the script needs the finished
# app, and the finished app needs the extension that the script is waiting
# on. The archive then stops with a cycle on DeviceActivityMonitorExtension.
#
# Moving the embed phase in front of those scripts breaks the loop.
# Safe to run more than once, and a no-op when App Guard and widgets are off.

require 'xcodeproj'

SCRIPT_PHASES = [
  '[CP] Check Pods Manifest.lock',
  '[CP] Embed Pods Frameworks',
  '[CP] Copy Pods Resources',
  'Thin Binary',
  'Run Script',
].freeze

def order_extension_embed(project)
  target = project.targets.find { |t| t.name == 'Runner' }
  raise "Could not find the Runner target" unless target

  embed = target.copy_files_build_phases.find { |phase| phase.name == 'Embed Foundation Extensions' }
  unless embed
    puts 'Embed Foundation Extensions is not in this project.'
    return
  end

  phases = target.build_phases
  first_script = phases.find { |phase| phase.respond_to?(:name) && SCRIPT_PHASES.include?(phase.name) }
  unless first_script
    puts 'No Flutter or CocoaPods script phase to move ahead of.'
    return
  end

  embed_index = phases.index(embed)
  script_index = phases.index(first_script)
  if embed_index < script_index
    puts "Embed Foundation Extensions is already before #{first_script.name}."
    return
  end

  phases.delete(embed)
  phases.insert(phases.index(first_script), embed)
  puts "Moved Embed Foundation Extensions before #{first_script.name}."
end

if $PROGRAM_NAME == __FILE__
  ios_dir = File.expand_path('..', __dir__)
  project_path = File.join(ios_dir, 'Runner.xcodeproj')
  project = Xcodeproj::Project.open(project_path)
  order_extension_embed(project)
  project.save
end
