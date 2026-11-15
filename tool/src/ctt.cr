require "json"
require "./ctt/**"

module Ctt
  # The version in shard.yml, read as cttt compiles, so it's kept in one place.
  VERSION = {{ read_file("#{__DIR__}/../shard.yml").lines.find(&.starts_with?("version:")).split(":").last.strip }}
end
