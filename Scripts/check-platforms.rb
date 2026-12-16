# frozen_string_literal: true

require "formulary"
require "simulate_system"

platforms = { linux: "linux", sequoia: "macos" }
cpus = { arm: :arm64, intel: :x86_64 }
formulae = %w[aelab bsa swift-agent]

platforms.each do |os, platform|
  cpus.each do |arch, cpu|
    Homebrew::SimulateSystem.with(os: os, arch: arch) do
      formulae.each do |name|
        formula = Formulary.factory("tadija/tap/#{name}")
        requirements = formula.requirements
        expected = "#{platform}-#{cpu}.tar.gz"
        raise "#{name}: expected #{expected}" unless formula.stable.url.end_with?(expected)

        architectures = requirements.grep(ArchRequirement).map(&:arch)
        raise "#{name}: incorrect CPU requirement for #{os}/#{arch}" if architectures != [cpu]

        macos = requirements.grep(MacOSRequirement)
        if os == :linux
          raise "#{name}: macOS requirement on Linux" unless macos.empty?
        elsif macos.length != 1 || macos.first.version != MacOSVersion.new("15")
          raise "#{name}: incorrect macOS requirement"
        end
        puts "#{name}: #{platform}/#{cpu} URL and requirements verified"
      end
    end
  end
end
