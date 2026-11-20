module Ctt
  class CLI
    # Whether cttt runs under an agent, as the environment says.
    module Agent
      ENV_AGENT     = "CTT_AGENT"
      ENV_ANY_AGENT = "AGENT"
      # The variables agents set for themselves today: Claude Code, Cursor,
      # Gemini CLI, Codex and Cline.
      ENV_AGENTS = ["CLAUDECODE", "CURSOR_AGENT", "GEMINI_CLI", "CODEX_SANDBOX", "CLINE_ACTIVE"]
      AGENT_OFF  = "0"

      # CTT_AGENT=1, the `AGENT` variable an agent sets with its name (the
      # agents.md proposal), or an agent's own variable; CTT_AGENT=0 says no.
      def self.detected? : Bool
        setting = ENV[ENV_AGENT]?.presence
        return setting != AGENT_OFF if setting

        ([ENV_ANY_AGENT] + ENV_AGENTS).any? { |name| ENV[name]?.presence }
      end
    end
  end
end
