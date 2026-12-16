# frozen_string_literal: true

require "cache_store"
require "formulary"
require "linkage_checker"

# Agent Linux releases intentionally link to the distribution's libcurl.
# Retain every other check performed by `brew linkage --test`.
CacheStoreDatabase.use(:linkage) do |db|
  %w[aelab bsa swift-agent].each do |name|
    formula = Formulary.factory("tadija/tap/#{name}")
    keg = formula.any_installed_keg
    raise "#{name} is not installed" unless keg

    checker = LinkageChecker.new(keg, cache_db: db, rebuild_cache: true)
    if OS.linux? && name != "aelab"
      checker.unwanted_system_dylibs.reject! { |library| File.basename(library) == "libcurl.so.4" }
    end
    checker.display_test_output
    raise "#{name}: invalid library linkage" if checker.broken_library_linkage?(test: true)

    puts "#{name}: linkage verified"
  end
end
