module Ctt
  # The docs, read from the repo when cttt is compiled, so `cttt help` needs no
  # files.
  class Help
    record Doc, path : String, text : String

    # A topic with no agents' version is refused to an agent.
    record Topic, name : String, human : Doc?, agent : Doc? do
      def doc(agent : Bool) : Doc?
        agent ? @agent : @human
      end
    end

    macro doc(path)
      Doc.new({{ path }}, {{ read_file(__DIR__ + "/../../../" + path) }})
    end

    TOPICS = [
      Topic.new("language", doc("lang/README.md"), doc("lang/agents/language.md")),
      Topic.new("sheet", doc("lang/sheet.md"), nil),
      Topic.new("tree", doc("lang/tree.md"), nil),
      Topic.new("schema", doc("lang/schema.md"), nil),
      Topic.new("attribute", doc("lang/attribute.md"), nil),
      Topic.new("extension", doc("lang/extension.md"), nil),
      Topic.new("cross-link", doc("lang/cross-link.md"), nil),
      Topic.new("collection", doc("lang/collection.md"), nil),
      Topic.new("rule", doc("lang/rule.md"), nil),
      Topic.new("selector", doc("lang/selector.md"), nil),
      Topic.new("declaration", doc("lang/declaration.md"), nil),
      Topic.new("function", doc("lang/function.md"), nil),
      Topic.new("target", doc("lang/target.md"), nil),
      Topic.new("import", doc("lang/import.md"), nil),
      Topic.new("export", doc("lang/export.md"), nil),
      Topic.new("layer", doc("lang/layer.md"), nil),
      Topic.new("transformation", doc("lang/transformation.md"), nil),
      Topic.new("config", doc("lang/config.md"), nil),
      Topic.new("errors", doc("lang/errors.md"), nil),
      Topic.new("cli", doc("docs/cli.md"), doc("docs/agents/cli.md")),
      Topic.new("inspect", doc("docs/inspect.md"), doc("docs/agents/inspect.md")),
      Topic.new("examples", doc("lang/examples/README.md"), doc("lang/agents/examples.md")),
      Topic.new("unbuilt", nil, doc("lang/agents/unbuilt.md")),
    ]

    # The docs index, whose agents table says what an agent reads.
    INDEX = doc("docs/README.md")

    LINK = /(\()?\[([^\]\n]+)\]\(([^)\s]+)\)(\))?/
    # A reference link's target, on a line of its own: `[label]: target`.
    DEFINITION = /^\[([^\]\n]+)\]: (\S+)\n/m
    # A reference link, `[text][label]`, or a shortcut one, `[label]`.
    REFERENCE    = /\[([^\]\n]+)\](?:\[([^\]\n]+)\]|(?![(:\[]))/
    AGENTS_TABLE = /<details>.*?\n(\|.*?)\n\n(.*?)\n\n<\/details>/m
    CODE_BLOCK   = /^( *)```\w*\n(.*?)^\1```\n/m
    CSS_FENCE    = /^( *)```css$/m
    DETAILS      = /^<details>\n<summary>([^\n]*)<\/summary>\n\n(.*?)\n<\/details>\n/m
    TABLE        = /^\|[^\n]*\|\n\|[- |]+\|\n(?:\|[^\n]*\|\n)*/m
    ALERT        = /^> \[!(\w+)\]\n>\n((?:>[^\n]*\n)*)/m

    # The info and warning ones are inspect's.
    ALERTS = {
      "NOTE"      => {"i", Colorize::ColorANSI::Cyan},
      "TIP"       => {"+", Colorize::ColorANSI::Green},
      "IMPORTANT" => {"*", Colorize::ColorANSI::Magenta},
      "WARNING"   => {"!", Colorize::ColorANSI::Yellow},
      "CAUTION"   => {"x", Colorize::ColorANSI::Red},
    }

    HEADING = /^#+ [^\n]*/m

    # The most several sections a search finds print whole, in characters;
    # past it, their headings alone.
    SEARCH_LIMIT = 3_000
    SNIPPET      = /``[^\n]+?``|`[^`\n]+`/

    WIDTH     = 80
    LIST_ITEM = /^ *(?:[-*]|\d+\.) /
    WORD      = /(?:'#{COMMAND} [^']*'|\S)+/
    COMMAND   = "cttt help"
    USAGE     = "#{COMMAND} <topic>"
    # The language's index, whose links mean the topics.
    TOPICS_INDEX = "lang/README.md"

    def self.names(agent : Bool) : Array(String)
      TOPICS.select(&.doc(agent)).map(&.name)
    end

    def self.find(name : String) : Topic?
      TOPICS.find { |topic| topic.name == name }
    end

    def initialize(@agent : Bool, @paint : Output::Paint = Output::Paint.plain)
    end

    def render(name : String?) : String
      return @agent ? agent_index : index unless name

      topic = Help.find(name).not_nil!

      convert(topic.doc(@agent).not_nil!)
    end

    def search(words : String, name : String?) : String?
      wanted = words.downcase.split
      topics = name ? [Help.find(name).not_nil!] : TOPICS
      found = topics.flat_map do |topic|
        doc = topic.doc(@agent) || next [] of String
        sections(inlined(doc.text)).select { |section| wanted.all? { |word| section.downcase.includes?(word) } }
          .map { |section| found_section(topic.name, doc, section) }
      end
      return nil if found.empty?
      return headings(words, found) if found.size > 1 && found.sum(&.size) > SEARCH_LIMIT

      found.join('\n')
    end

    private def headings(words : String, found : Array(String)) : String
      "#{found.size} sections hold '#{words}'; add a word, or open one:\n" +
        found.join { |section| section.lines.first + "\n" }
    end

    # Each line, and whether it's code: a fence's line or one inside it.
    private def each_coded(lines : Enumerable(String), & : String, Bool ->) : Nil
      fenced = false
      lines.each do |line|
        fence = line.lstrip.starts_with?("```")
        fenced = !fenced if fence
        yield line, fence || fenced
      end
    end

    private def sections(text : String) : Array(String)
      sections = [] of String
      each_coded(text.each_line(chomp: false)) do |line, code|
        sections << "" if sections.empty? || (!code && line.matches?(/\A#+ /))
        sections[-1] += line
      end

      sections
    end

    private def found_section(name : String, doc : Doc, section : String) : String
      heading, _, body = section.partition('\n')
      title = heading.sub(/\A#+ /, "")

      convert(Doc.new(doc.path, "## #{name}: #{title} ('#{COMMAND} #{name}')\n#{body}"))
    end

    def convert(doc : Doc) : String
      text = wrapped(realigned(linked(Doc.new(doc.path, inlined(doc.text)))))

      @agent ? as_cttl(text) : untagged(headed(marked(indented(snipped(text)))))
    end

    # A heading keeps its own colour, and an alert colours its own.
    private def snipped(text : String) : String
      lines = [] of String
      each_coded(text.split('\n')) do |line, code|
        kept = code || line.starts_with?('#') || line.starts_with?('>') || line.starts_with?('<')
        lines << (kept ? line : line.gsub(SNIPPET) { |found| snippet(found) })
      end

      lines.join('\n')
    end

    private def snippet(code : String) : String
      @paint.gray(code)
    end

    # Code is indented by now, so a `#` line is a heading.
    private def headed(text : String) : String
      text.gsub(HEADING) { |heading| @paint.style(heading, :light_blue, bold: true) }
    end

    private def untagged(text : String) : String
      text.gsub(DETAILS) do |_, found|
        summary = found[1].gsub(/<code>(.*?)<\/code>/) { snippet("`#{$1}`") }

        "  #{summary}\n\n" + found[2].lines.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

    # A link turned into its command makes a line longer.
    private def wrapped(text : String) : String
      result = [] of String
      paragraph = [] of String
      each_coded(text.split('\n')) do |line, code|
        if code || !prose?(line)
          result.concat(refilled(paragraph))
          paragraph.clear
          result << line
          next
        end

        if paragraph.any? && (line.lchop("> ").matches?(LIST_ITEM) || quoted?(line) != quoted?(paragraph.first))
          result.concat(refilled(paragraph))
          paragraph.clear
        end

        paragraph << line
      end

      result.concat(refilled(paragraph))

      result.join('\n')
    end

    private def quoted?(line : String) : Bool
      line.starts_with?("> ")
    end

    private def prose?(line : String) : Bool
      body = line.lchop("> ")

      !body.empty? && body != ">" && !body.starts_with?('|') && !body.starts_with?('#') &&
        !body.starts_with?("---") && !body.starts_with?("[!") && !body.starts_with?('<')
    end

    # A command is never broken.
    private def refilled(paragraph : Array(String)) : Array(String)
      return paragraph.dup if paragraph.all? { |line| line.size <= WIDTH }

      quote = paragraph.first.starts_with?("> ") ? "> " : ""
      text = paragraph.join(' ') { |line| line.lchop(quote) }
      marker = text[LIST_ITEM]? || ""
      prefix, hang = quote + marker, quote + " " * marker.size
      lines = [] of String
      line = nil
      text.lchop(marker).scan(WORD) do |word|
        longer = line ? "#{line} #{word[0]}" : "#{prefix}#{word[0]}"
        if line && longer.size > WIDTH
          lines << line
          longer = "#{hang}#{word[0]}"
        end

        line = longer
      end

      lines << line.not_nil!
    end

    # Its text styled as inspect's info.
    private def marked(text : String) : String
      text.gsub(ALERT) do |_, found|
        first, *rest = found[2].lines.map { |line| body(line.lchop('>').strip) }
        sign, color = ALERTS.fetch(found[1], ALERTS["WARNING"])
        mark = @paint.style(sign, color, bold: true)

        "#{mark} #{first}\n" + rest.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

    private def body(line : String) : String
      line.empty? ? line : @paint.style(line, :dark_gray, italic: true)
    end

    # A human doc says css for its highlighting.
    private def as_cttl(text : String) : String
      text.gsub(CSS_FENCE) { |_, found| "#{found[1]}```cttl" }
    end

    # One in a list item keeps the item's indent too.
    private def indented(text : String) : String
      text.gsub(CODE_BLOCK) do |_, found|
        found[2].lines.join do |line|
          code = line.lstrip

          line.empty? ? "\n" : "    #{line[0, line.size - code.size]}#{snippet(code)}\n"
        end
      end
    end

    private def index : String
      "#{USAGE}\n\n#{topic_list}\n"
    end

    private def topic_list : String
      docs = TOPICS.compact_map { |topic| topic.doc(@agent).try { |doc| {topic.name, doc} } }
      width = docs.max_of(&.[0].size)

      docs.join('\n') { |name, doc| "  #{name.ljust(width)}  #{doc.text.lines.first.lchop("# ")}" }
    end

    # Keeps the rows whose file is one cttt prints, each with the rows
    # continuing it.
    private def agent_index : String
      table = inlined(INDEX.text).match(AGENTS_TABLE).not_nil!
      head, _, *rows = table[1].lines
      kept = true
      rows = rows.map { |row| linked(row, Path[INDEX.path].parent) }.select do |row|
        read, file = row.split('|')[1, 2].map(&.strip)
        kept = file.includes?(COMMAND) unless read.empty? && file.empty?
        kept
      end

      "#{USAGE}\n\n#{aligned([head] + rows)}\n\n#{linked(table[2], Path[INDEX.path].parent)}\n\n#{topic_list}\n"
    end

    # Links turned into commands change the cells' widths.
    private def realigned(text : String) : String
      text.gsub(TABLE) do |table|
        head, _, *rows = table.lines

        "#{aligned([head] + rows)}\n"
      end
    end

    private def aligned(rows : Array(String)) : String
      cells = rows.map { |row| row.strip.strip('|').split(" | ").map(&.strip) }
      widths = cells.transpose.map(&.max_of(&.size))
      rule = "| #{widths.join(" | ") { |width| "-" * width }} |"
      lines = cells.map { |row| "| #{row.zip(widths).join(" | ") { |cell, width| cell.ljust(width) }} |" }

      ([lines.first, rule] + lines[1..]).join('\n')
    end

    # Reference links go inline so the rest reads one kind of link.
    private def inlined(text : String) : String
      targets = {} of String => String
      text = text.gsub(DEFINITION) do |_, found|
        targets[found[1].downcase] = found[2]
        ""
      end
      return text if targets.empty?

      text.gsub(REFERENCE) do |link, found|
        target = targets[(found[2]? || found[1]).downcase]?
        target ? "[#{found[1]}](#{target})" : link
      end.rstrip + "\n"
    end

    private def linked(doc : Doc) : String
      linked(doc.text, Path[doc.path].parent)
    end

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

    # Under an agent, a human doc with an agent version leads nowhere, but the
    # language's index still means the topics.
    private def command_for(target : String, folder : Path) : String?
      return if target.starts_with?('#') || target.includes?("://")

      # The carried docs' paths use `/`, a Windows path too.
      path = (folder / target.split('#').first).normalize.to_posix.to_s
      topic = topic_at(path) || return
      name = topic.name
      if @agent && topic.agent && topic.human.try(&.path) == path
        return unless path == TOPICS_INDEX

        name = "<topic>"
      end

      "'#{COMMAND} #{name}'"
    end

    private def topic_at(path : String) : Topic?
      TOPICS.find { |topic| topic.human.try(&.path) == path || topic.agent.try(&.path) == path }
    end
  end
end
