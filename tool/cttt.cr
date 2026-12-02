require "ctt_cli"

STARTING_HEAP_BYTES = 256 * 1024 * 1024

lib LibGC
  fun expand_hp = GC_expand_hp(bytes : Word) : Int
end

LibGC.expand_hp(STARTING_HEAP_BYTES)
exit Ctt::CLI.new(ARGV).run
