module Ctt
  # The docs, read from the repo when cttt is compiled, so `cttt help` needs no
  # files: a doc per topic, and an agent's version where an agents/ folder has one.
  # A link to another carried doc prints as the command that shows it.
  class Help
    record Doc, path : String, text : String

    # A topic's doc for people, its agents' version, or both; one with no
    # agents' version is refused to an agent.
    record Topic, name : String, human : Doc?, agent : Doc?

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
      Topic.new("import", doc("lang/import.md"), nil),
      Topic.new("rule", doc("lang/rule.md"), nil),
      Topic.new("selector", doc("lang/selector.md"), nil),
      Topic.new("declaration", doc("lang/declaration.md"), nil),
      Topic.new("function", doc("lang/function.md"), nil),
      Topic.new("target", doc("lang/target.md"), nil),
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

    # Each alert type's mark and its colour, the info and warning ones
    # inspect's.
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

    # The topics a reader can open: an agent's have an agents' version,
    # people's a doc for people.
    def self.names(agent : Bool) : Array(String)
      TOPICS.select { |topic| agent ? topic.agent : topic.human }.map(&.name)
    end

    def self.find(name : String) : Topic?
      TOPICS.find { |topic| topic.name == name }
    end

    def initialize(@agent : Bool, @paint : Output::Paint = Output::Paint.plain)
    end

    # A topic's doc, or with none, the list of topics.
    def render(name : String?) : String
      return @agent ? agent_index : index unless name

      topic = Help.find(name).not_nil!

      convert((@agent ? topic.agent : topic.human).not_nil!)
    end

    # The sections, heading to heading, holding every word of `words`, case
    # aside, across the topics the reader can open or in the one named; each
    # under its topic and heading, with the command printing the whole topic.
    def search(words : String, name : String?) : String?
      wanted = words.downcase.split
      topics = name ? [Help.find(name).not_nil!] : TOPICS
      found = topics.flat_map do |topic|
        doc = (@agent ? topic.agent : topic.human) || next [] of String
        sections(inlined(doc.text)).select { |section| wanted.all? { |word| section.downcase.includes?(word) } }
          .map { |section| found_section(topic.name, doc, section) }
      end
      return nil if found.empty?
      return headings(words, found) if found.size > 1 && found.sum(&.size) > SEARCH_LIMIT

      found.join('\n')
    end

    # Sections too many to print: their headings alone, each with the command
    # printing its topic, so another word narrows them.
    private def headings(words : String, found : Array(String)) : String
      "#{found.size} sections hold '#{words}'; add a word, or open one:\n" +
        found.join { |section| section.lines.first + "\n" }
    end

    # A doc's markdown cut before each heading, a `#` line in code being none.
    private def sections(text : String) : Array(String)
      sections = [] of String
      fenced = false
      text.each_line(chomp: false) do |line|
        fenced = !fenced if line.lstrip.starts_with?("```")
        sections << "" if sections.empty? || (!fenced && line.matches?(/\A#+ /))
        sections[-1] += line
      end

      sections
    end

    # A section headed by its topic and heading, the rest as its reader gets it.
    private def found_section(name : String, doc : Doc, section : String) : String
      heading, _, body = section.partition('\n')
      title = heading.sub(/\A#+ /, "")

      convert(Doc.new(doc.path, "## #{name}: #{title} ('#{COMMAND} #{name}')\n#{body}"))
    end

    # A doc as its reader gets it: links as the commands printing them,
    # tables realigned, and for people, code and alerts as a terminal shows
    # them, styled when the paint is.
    def convert(doc : Doc) : String
      text = wrapped(realigned(linked(Doc.new(doc.path, inlined(doc.text)))))

      @agent ? as_cttl(text) : untagged(headed(marked(indented(snipped(text)))))
    end

    # Each inline snippet in prose and tables grayed as code, its backticks
    # kept; a heading keeps its own colour, and an alert colours its own.
    private def snipped(text : String) : String
      fenced = false
      text.split('\n').join('\n') do |line|
        fence = line.lstrip.starts_with?("```")
        fenced = !fenced if fence
        next line if fence || fenced || line.starts_with?('#') || line.starts_with?('>') || line.starts_with?('<')

        line.gsub(SNIPPET) { |code| snippet(code) }
      end
    end

    private def snippet(code : String) : String
      @paint.gray(code)
    end

    # Each heading bold and coloured; code is indented by now, so a `#` line
    # is a heading.
    private def headed(text : String) : String
      text.gsub(HEADING) { |heading| @paint.style(heading, :light_blue, bold: true) }
    end

    # Each collapsed block shown open and indented, its tags dropped and its
    # summary a line.
    private def untagged(text : String) : String
      text.gsub(DETAILS) do |_, found|
        summary = found[1].gsub(/<code>(.*?)<\/code>/) { snippet("`#{$1}`") }

        "  #{summary}\n\n" + found[2].lines.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

    # Each paragraph, list item and quoted one refilled to WIDTH, where a link
    # turned into its command made a line longer; code, tables and headings
    # stay as they are.
    private def wrapped(text : String) : String
      result = [] of String
      paragraph = [] of String
      fenced = false
      text.split('\n').each do |line|
        if fenced || line.lstrip.starts_with?("```") || !prose?(line)
          result.concat(refilled(paragraph))
          paragraph.clear
          fenced = !fenced if line.lstrip.starts_with?("```")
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

    # A paragraph's words filled greedily, its first line keeping its list
    # marker and the rest aligned past it; one that fits stays as written,
    # and a command is never broken.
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

    # Each alert unquoted, its type an ASCII mark starting its first line and
    # its later lines aligned past it, its text styled as inspect's info.
    private def marked(text : String) : String
      text.gsub(ALERT) do |_, found|
        first, *rest = found[2].lines.map { |line| body(line.lchop('>').strip) }
        sign, color = ALERTS.fetch(found[1], ALERTS["WARNING"])
        mark = @paint.style(sign, color, bold: true)

        "#{mark} #{first}\n" + rest.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

    # An alert's line in gray italics, its snippets with it.
    private def body(line : String) : String
      line.empty? ? line : @paint.style(line, :dark_gray, italic: true)
    end

    # Each sheet fenced as cttl, where a human doc says css for its
    # highlighting.
    private def as_cttl(text : String) : String
      text.gsub(CSS_FENCE) { |_, found| "#{found[1]}```cttl" }
    end

    # Each code block's lines indented and grayed, its fences dropped, as a
    # terminal shows code; one in a list item keeps the item's indent too.
    private def indented(text : String) : String
      text.gsub(CODE_BLOCK) do |_, found|
        found[2].lines.join do |line|
          code = line.lstrip

          line.empty? ? "\n" : "    #{line[0, line.size - code.size]}#{snippet(code)}\n"
        end
      end
    end

    # Each topic and its doc's title.
    private def index : String
      "#{USAGE}\n\n#{topic_list}\n"
    end

    # Each topic the reader can open, and its doc's title.
    private def topic_list : String
      docs = TOPICS.compact_map { |topic| (@agent ? topic.agent : topic.human).try { |doc| {topic.name, doc} } }
      width = docs.max_of(&.[0].size)

      docs.join('\n') { |name, doc| "  #{name.ljust(width)}  #{doc.text.lines.first.lchop("# ")}" }
    end

    # The docs index's agents table, keeping the rows whose file is one cttt
    # prints, each with the rows continuing it, then the note under it and the
    # topics.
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

    # Each table aligned again, as links turned into commands change its
    # cells' widths.
    private def realigned(text : String) : String
      text.gsub(TABLE) do |table|
        head, _, *rows = table.lines

        "#{aligned([head] + rows)}\n"
      end
    end

    # A markdown table, its cells padded to each column's widest.
    private def aligned(rows : Array(String)) : String
      cells = rows.map { |row| row.strip.strip('|').split(" | ").map(&.strip) }
      widths = cells.transpose.map(&.max_of(&.size))
      rule = "| #{widths.join(" | ") { |width| "-" * width }} |"
      lines = cells.map { |row| "| #{row.zip(widths).join(" | ") { |cell, width| cell.ljust(width) }} |" }

      ([lines.first, rule] + lines[1..]).join('\n')
    end

    # Each reference link written inline, its definition dropped, so the rest
    # reads one kind of link.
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

    # The command printing a link's target, if cttt carries it. Under an
    # agent, a human doc with an agent version leads nowhere, but the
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
