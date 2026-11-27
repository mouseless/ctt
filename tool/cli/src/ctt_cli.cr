require "ctt_write"
require "./ctt/**"

module Ctt
  VERSION = {{ read_file("#{__DIR__}/../../shard.yml").lines.find(&.starts_with?("version:")).split(":").last.strip }}
end
