module Ctt
  class CLI
    class HelpCommand
      def initialize(@reporter : Reporter, @agent : Bool)
      end

      def run(topic : String?, search : String?) : Int32
        output = @reporter.output
        help = Help.new(@agent, @reporter.paint(output))
        if words = search
          output.print help.search(words, topic) || raise NoSectionError.new(words)
        else
          output.print help.render(topic)
        end

        EXIT_SUCCESS
      end
    end
  end
end
