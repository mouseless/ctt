module Ctt
  class CLI
    module Agent
      ENV_AGENT     = "CTT_AGENT"
      ENV_ANY_AGENT = "AGENT"
      ENV_AGENTS    = ["CLAUDECODE", "CURSOR_AGENT", "GEMINI_CLI", "CODEX_SANDBOX", "CLINE_ACTIVE"]
      AGENT_OFF     = "0"

      def self.detected? : Bool
        setting = ENV[ENV_AGENT]?.presence
        return setting != AGENT_OFF if setting

        ([ENV_ANY_AGENT] + ENV_AGENTS).any? { |name| ENV[name]?.presence }
      end
    end
  end
end
