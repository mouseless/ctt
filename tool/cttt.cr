require "./cli/src/ctt_cli"

exit Ctt::CLI.new(ARGV).run
