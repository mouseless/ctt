module Bake
  # The docs, read from docs/ when bake is compiled, so `bake help` needs no
  # files: a doc per topic, and an agent's version where docs/agents/ has one.
  # A link to another carried doc prints as the command that shows it.
  class Help
    record Doc, path : String, text : String

    record Topic, name : String, human : Doc, agent : Doc?

    macro doc(path)
      Doc.new({{ path }}, {{ read_file(__DIR__ + "/../../../docs/" + path) }})
    end

    TOPICS = [
      Topic.new("language", doc("language/README.md"), doc("agents/language.md")),
      Topic.new("sheets", doc("language/sheets.md"), nil),
      Topic.new("model", doc("language/model.md"), nil),
      Topic.new("selectors", doc("language/selectors.md"), nil),
      Topic.new("declarations", doc("language/declarations.md"), nil),
      Topic.new("order", doc("language/order.md"), nil),
      Topic.new("annotations", doc("language/annotations.md"), nil),
      Topic.new("relations", doc("language/relations.md"), nil),
      Topic.new("slots", doc("language/slots.md"), nil),
      Topic.new("nodes", doc("language/nodes.md"), nil),
      Topic.new("expressions", doc("language/expressions.md"), nil),
      Topic.new("functions", doc("language/functions.md"), nil),
      Topic.new("errors", doc("language/errors.md"), nil),
      Topic.new("cli", doc("cli.md"), doc("agents/cli.md")),
      Topic.new("inspect", doc("inspect.md"), doc("agents/inspect.md")),
      Topic.new("examples", doc("examples.md"), nil),
    ]

    # The docs index, whose agents table says what an agent reads.
    INDEX = doc("README.md")

    LINK         = /(\()?\[([^\]\n]+)\]\(([^)\s]+)\)(\))?/
    AGENTS_TABLE = /<details>.*?\n(\|.*?)\n\n(.*?)\n\n<\/details>/m
    COMMAND      = "bake help"
    USAGE        = "#{COMMAND} <topic>"
    FOLDER_INDEX = "/README.md"

    def self.names : Array(String)
      TOPICS.map(&.name)
    end

    def self.find(name : String) : Topic?
      TOPICS.find { |topic| topic.name == name }
    end

    def initialize(@agent : Bool)
    end

    # A topic's doc, or with none, the list of topics.
    def render(name : String?) : String
      return @agent ? agent_index : index unless name

      topic = Help.find(name).not_nil!
      doc = @agent ? (topic.agent || topic.human) : topic.human

      linked(doc)
    end

    # Each topic and its doc's title.
    private def index : String
      "#{USAGE}\n\n#{topic_list}\n"
    end

    private def topic_list : String
      width = Help.names.max_of(&.size)

      TOPICS.join('\n') { |topic| "  #{topic.name.ljust(width)}  #{topic.human.text.lines.first.lchop("# ")}" }
    end

    # The docs index's agents table, keeping the rows whose file is one bake
    # prints, then the note under it and the topics.
    private def agent_index : String
      table = INDEX.text.match(AGENTS_TABLE).not_nil!
      head, _, *rows = table[1].lines
      rows = rows.map { |row| linked(row, Path["."]) }.select { |row| row.split(" | ")[1].includes?(COMMAND) }

      "#{USAGE}\n\n#{aligned([head] + rows)}\n\n#{linked(table[2], Path["."])}\n\n#{topic_list}\n"
    end

    # A markdown table, its cells padded to each column's widest.
    private def aligned(rows : Array(String)) : String
      cells = rows.map { |row| row.strip.strip('|').split(" | ").map(&.strip) }
      widths = cells.transpose.map(&.max_of(&.size))
      rule = "| #{widths.join(" | ") { |width| "-" * width }} |"
      lines = cells.map { |row| "| #{row.zip(widths).join(" | ") { |cell, width| cell.ljust(width) }} |" }

      ([lines.first, rule] + lines[1..]).join('\n')
    end

    private def linked(doc : Doc) : String
      linked(doc.text, Path[doc.path].parent)
    end

    # Each link to a carried doc as the command printing it, and any other as
    # its text.
    private def linked(text : String, folder : Path) : String
      text.gsub(LINK) do |link, found|
        command = command_for(found[3], folder)
        words = found[2]
        open, close = found[1]?, found[4]?
        if command.nil?
          "#{open}#{words}#{close}"
        elsif words.matches?(/\.md\z|\/\z/)
          "#{open}#{command}#{close}"
        elsif open && close
          "(#{words}, #{command})"
        else
          "#{open}#{words} (#{command})#{close}"
        end
      end
    end

    # The command printing a link's target, if bake carries it. Under an
    # agent, a human doc with an agent version leads nowhere, but its folder's
    # index still means the folder's topics.
    private def command_for(target : String, folder : Path) : String?
      return if target.starts_with?('#') || target.includes?("://")

      path = (folder / target.split('#').first).normalize.to_s
      topic = topic_at(path) || return
      name = topic.name
      if @agent && topic.agent && topic.human.path == path
        return unless path.ends_with?(FOLDER_INDEX)

        name = "<topic>"
      end

      "`#{COMMAND} #{name}`"
    end

    private def topic_at(path : String) : Topic?
      TOPICS.find { |topic| topic.human.path == path || topic.agent.try(&.path) == path }
    end
  end
end
