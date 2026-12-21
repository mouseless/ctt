module Ctt
  class Help
    TOPICS = [
      Topic.new("language", doc("lang/README.md"), doc("lang/agents/language.md")),
      Topic.new("sheet", doc("lang/sheet.md"), nil),
      Topic.new("tree", doc("lang/tree.md"), nil),
      Topic.new("schema", doc("lang/schema.md"), nil),
      Topic.new("attribute", doc("lang/attribute.md"), doc("lang/agents/attribute.md")),
      Topic.new("extension", doc("lang/extension.md"), nil),
      Topic.new("cross-link", doc("lang/cross-link.md"), nil),
      Topic.new("collection", doc("lang/collection.md"), nil),
      Topic.new("rule", doc("lang/rule.md"), nil),
      Topic.new("selector", doc("lang/selector.md"), doc("lang/agents/selector.md")),
      Topic.new("declaration", doc("lang/declaration.md"), nil),
      Topic.new("function", doc("lang/function.md"), doc("lang/agents/function.md")),
      Topic.new("target", doc("lang/target.md"), doc("lang/agents/target.md")),
      Topic.new("import", doc("lang/import.md"), nil),
      Topic.new("export", doc("lang/export.md"), nil),
      Topic.new("layer", doc("lang/layer.md"), doc("lang/agents/layer.md")),
      Topic.new("transformation", doc("lang/transformation.md"), nil),
      Topic.new("config", doc("lang/config.md"), nil),
      Topic.new("errors", doc("lang/errors.md"), nil),
      Topic.new("tool", doc("docs/tool.md"), doc("docs/agents/tool.md")),
      Topic.new("inspect", doc("docs/inspect.md"), doc("docs/agents/inspect.md")),
      Topic.new("examples", doc("lang/examples/README.md"), doc("lang/agents/examples.md")),
      Topic.new("unbuilt", nil, doc("lang/agents/unbuilt.md")),
    ] + subtopics("attribute", "lang/attribute.md", "data-types") +
             subtopics("function", "lang/function.md", "functions") +
             subtopics("selector", "lang/selector.md", "selectors")
    TOPICS_INDEX = "lang/README.md"

    SUBTOPIC_SEPARATOR = ' '
    SUBTOPIC_INDENT    = "    "

    SECTION_HEADING = "## "
    SECTION_NAME    = /`([^`]+)`/

    INDEX                 = doc("docs/README.md")
    INDEX_READ_BY_SECTION = "a section"

    PATTERN_LINK         = /(\()?\[([^\]\n]+)\]\(([^)\s]+)\)(\))?/
    PATTERN_DEFINITION   = /^\[([^\]\n]+)\]: (\S+)\n(?:\n(?!\[[^\]\n]+\]: ))?/m
    PATTERN_REFERENCE    = /\[([^\]\n]+)\](?:\[([^\]\n]+)\]|(?![(:\[]))/
    PATTERN_AGENTS_TABLE = /<details>.*?\n(\|.*?)\n\n(.*?)\n\n<\/details>/m
    PATTERN_CODE_BLOCK   = /^( *)```\w*\n(.*?)^\1```\n/m
    PATTERN_CSS_FENCE    = /^( *)```css$/m
    PATTERN_DETAILS      = /^<details>\n<summary>([^\n]*)<\/summary>\n\n(.*?)\n<\/details>\n/m
    PATTERN_TABLE        = /^\|[^\n]*\|\n\|[- |]+\|\n(?:\|[^\n]*\|\n)*/m
    PATTERN_ALERT        = /^> \[!(\w+)\]\n>\n((?:>[^\n]*\n)*)/m
    PATTERN_HEADING      = /^#+ [^\n]*/m
    PATTERN_SNIPPET      = /``[^\n]+?``|`[^`\n]+`/
    PATTERN_LIST_ITEM    = /^ *(?:[-*]|\d+\.) /
    PATTERN_WORD         = /(?:'#{COMMAND_NAME} [^']*'|\S)+/

    ALERTS = {
      "NOTE"      => {"i", Colorize::ColorANSI::Cyan},
      "TIP"       => {"+", Colorize::ColorANSI::Green},
      "IMPORTANT" => {"*", Colorize::ColorANSI::Magenta},
      "WARNING"   => {"!", Colorize::ColorANSI::Yellow},
      "CAUTION"   => {"x", Colorize::ColorANSI::Red},
    }

    SEARCH_LIMIT = 3_000

    WIDTH = 80

    COMMAND_NAME  = "cttt help"
    COMMAND_USAGE = "#{COMMAND_NAME} <topic>"

    record Doc, path : String, text : String

    record Topic, name : String, human : Doc?, agent : Doc? do
      def doc(agent : Bool) : Doc?
        agent ? @agent : @human
      end

      def parent : String?
        parent, separator, _ = @name.partition(SUBTOPIC_SEPARATOR)

        parent unless separator.empty?
      end

      def subtopic : String
        @name.partition(SUBTOPIC_SEPARATOR)[2]
      end
    end

    macro doc(path)
      Doc.new({{ path }}, {{ read_file(__DIR__ + "/../../../../" + path) }})
    end

    macro subtopics(parent, path, folder)
      {% names = [] of StringLiteral %}
      {% for part in read_file(__DIR__ + "/../../../../" + path).split("](#{folder.id}/")[1..] %}
        {% name = part.split(".md")[0] %}
        {% names << name unless names.includes?(name) %}
      {% end %}
      {% pages = path.split("/")[0..-2].join("/") + "/" + folder %}
      [
        {% for name in names.sort %}
          Topic.new("{{ parent.id }}#{SUBTOPIC_SEPARATOR}{{ name.id }}", doc({{ "#{pages.id}/#{name.id}.md" }}), nil),
        {% end %}
      ]
    end

    def self.names(agent : Bool) : Array(String)
      TOPICS.select(&.doc(agent)).map(&.name)
    end

    def self.find(name : String) : Topic?
      TOPICS.find { |topic| topic.name == name }
    end

    def self.parent?(name : String, agent : Bool) : Bool
      return find(name).try { |topic| !section_names(topic).empty? } || false if agent

      TOPICS.any? { |topic| topic.parent == name }
    end

    def self.section_names(topic : Topic) : Array(String)
      doc = topic.agent || return [] of String

      agent_sections(doc).flat_map(&.[0])
    end

    def self.agent_section(parent : String, name : String) : String?
      doc = find(parent).try(&.agent) || return nil
      key = section_key(name)

      agent_sections(doc).find { |names, _| names.includes?(key) }.try(&.[1])
    end

    def self.section_key(name : String) : String
      name.lchop(':').chomp("()").downcase
    end

    private def self.agent_sections(doc : Doc) : Array({Array(String), String})
      sections = [] of {Array(String), String}
      fenced = false
      doc.text.each_line(chomp: false) do |line|
        fenced = !fenced if line.lstrip.starts_with?("```")
        if !fenced && line.starts_with?(SECTION_HEADING)
          sections << {heading_names(line.lchop(SECTION_HEADING).chomp), line}
        elsif !fenced && line.starts_with?("# ")
          sections.clear
        elsif last = sections.last?
          sections[-1] = {last[0], last[1] + line}
        end
      end

      sections
    end

    private def self.heading_names(title : String) : Array(String)
      named = title.scan(SECTION_NAME).map { |found| section_key(found[1]) }

      named.empty? ? [title.split.first.downcase] : named
    end

    def initialize(
      @agent : Bool,
      @paint : Output::Paint = Output::Paint.plain,
    )
    end

    def render(name : String?) : String
      return @agent ? agent_index : index unless name

      parent, separator, section = name.partition(SUBTOPIC_SEPARATOR)
      if @agent && !separator.empty?
        doc = Help.find(parent).not_nil!.agent.not_nil!

        return convert(Doc.new(doc.path, Help.agent_section(parent, section).not_nil!))
      end

      topic = Help.find(name).not_nil!
      return section_list(topic) if @agent && read_by_section?(topic)

      convert(topic.doc(@agent).not_nil!)
    end

    private def read_by_section?(topic : Topic) : Bool
      path = topic.agent.try(&.path) || return false
      table = inlined(INDEX.text).match(PATTERN_AGENTS_TABLE).not_nil!

      table[1].lines.any? do |row|
        read, file = row.split('|')[1, 2].map(&.strip)
        read == INDEX_READ_BY_SECTION && file.scan(PATTERN_LINK).any? do |link|
          Path[INDEX.path].parent.join(link[3]).normalize.to_posix.to_s == path
        end
      end
    end

    private def section_list(topic : Topic) : String
      sections = Help.section_names(topic)
      list = subtopic_list(topic.name, sections).lines.join('\n', &.lchop(SUBTOPIC_INDENT))

      "#{list}\n\nPrint one section: #{COMMAND_NAME} #{topic.name} #{sections.first}\n"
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

      convert(Doc.new(doc.path, "## #{name}: #{title} ('#{COMMAND_NAME} #{name}')\n#{body}"))
    end

    def convert(doc : Doc) : String
      text = wrapped(realigned(linked(Doc.new(doc.path, inlined(doc.text)))))

      @agent ? as_cttl(text) : untagged(headed(marked(indented(snipped(text)))))
    end

    private def snipped(text : String) : String
      lines = [] of String
      each_coded(text.split('\n')) do |line, code|
        kept = code || line.starts_with?('#') || line.starts_with?('>') || line.starts_with?('<')
        lines << (kept ? line : line.gsub(PATTERN_SNIPPET) { |found| snippet(found) })
      end

      lines.join('\n')
    end

    private def snippet(code : String) : String
      @paint.gray(code)
    end

    private def headed(text : String) : String
      text.gsub(PATTERN_HEADING) { |heading| @paint.style(heading, :light_blue, bold: true) }
    end

    private def untagged(text : String) : String
      text.gsub(PATTERN_DETAILS) do |_, found|
        summary = found[1].gsub(/<code>(.*?)<\/code>/) { snippet("`#{$1}`") }

        "  #{summary}\n\n" + found[2].lines.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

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

        if paragraph.any? && (line.lchop("> ").matches?(PATTERN_LIST_ITEM) || quoted?(line) != quoted?(paragraph.first))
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

    private def refilled(paragraph : Array(String)) : Array(String)
      return paragraph.dup if paragraph.all? { |line| line.size <= WIDTH }

      quote = paragraph.first.starts_with?("> ") ? "> " : ""
      text = paragraph.join(' ') { |line| line.lchop(quote) }
      marker = text[PATTERN_LIST_ITEM]? || ""
      prefix, hang = quote + marker, quote + " " * marker.size
      lines = [] of String
      line = nil
      text.lchop(marker).scan(PATTERN_WORD) do |word|
        longer = line ? "#{line} #{word[0]}" : "#{prefix}#{word[0]}"
        if line && longer.size > WIDTH
          lines << line
          longer = "#{hang}#{word[0]}"
        end

        line = longer
      end

      lines << line.not_nil!
    end

    private def marked(text : String) : String
      text.gsub(PATTERN_ALERT) do |_, found|
        first, *rest = found[2].lines.map { |line| body(line.lchop('>').strip) }
        sign, color = ALERTS.fetch(found[1], ALERTS["WARNING"])
        mark = @paint.style(sign, color, bold: true)

        "#{mark} #{first}\n" + rest.join { |line| line.empty? ? "\n" : "  #{line}\n" }
      end
    end

    private def body(line : String) : String
      line.empty? ? line : @paint.style(line, :dark_gray, italic: true)
    end

    private def as_cttl(text : String) : String
      text.gsub(PATTERN_CSS_FENCE) { |_, found| "#{found[1]}```cttl" }
    end

    private def indented(text : String) : String
      text.gsub(PATTERN_CODE_BLOCK) do |_, found|
        found[2].lines.join do |line|
          code = line.lstrip

          line.empty? ? "\n" : "    #{line[0, line.size - code.size]}#{snippet(code)}\n"
        end
      end
    end

    private def index : String
      "#{COMMAND_USAGE}\n\n#{topic_list}\n"
    end

    private def topic_list : String
      docs = TOPICS.compact_map { |topic| topic.doc(@agent).try { |doc| {topic.name, doc} } unless topic.parent }
      width = docs.max_of(&.[0].size)

      docs.join('\n') do |name, doc|
        row = "  #{name.ljust(width)}  #{doc.text.lines.first.lchop("# ")}"
        subtopics = TOPICS.select { |topic| topic.parent == name && topic.doc(@agent) }.map(&.subtopic)
        subtopics = Help.section_names(Help.find(name).not_nil!) if @agent

        subtopics.empty? ? row : "#{row}\n#{subtopic_list(name, subtopics)}"
      end
    end

    private def subtopic_list(name : String, subtopics : Array(String)) : String
      label = "#{SUBTOPIC_INDENT}#{name} <name>  "
      lines = [label]
      subtopics.each_with_index do |subtopic, at|
        word = at < subtopics.size - 1 ? "#{subtopic}," : subtopic
        lines << " " * label.size if lines.last.size + word.size > WIDTH
        lines[-1] += lines.last.ends_with?(' ') ? word : " #{word}"
      end

      lines.join('\n')
    end

    private def agent_index : String
      table = inlined(INDEX.text).match(PATTERN_AGENTS_TABLE).not_nil!
      head, _, *rows = table[1].lines
      kept = true
      rows = rows.map { |row| linked(row, Path[INDEX.path].parent) }.select do |row|
        read, file = row.split('|')[1, 2].map(&.strip)
        kept = file.includes?(COMMAND_NAME) unless read.empty? && file.empty?
        kept
      end

      "#{COMMAND_USAGE}\n\n#{aligned([head] + rows)}\n\n#{linked(table[2], Path[INDEX.path].parent)}\n\n#{topic_list}\n"
    end

    private def realigned(text : String) : String
      text.gsub(PATTERN_TABLE) do |table|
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

    private def inlined(text : String) : String
      targets = {} of String => String
      text = text.gsub(PATTERN_DEFINITION) do |_, found|
        targets[found[1].downcase] = found[2]
        ""
      end
      return text if targets.empty?

      text.gsub(PATTERN_REFERENCE) do |link, found|
        target = targets[(found[2]? || found[1]).downcase]?
        target ? "[#{found[1]}](#{target})" : link
      end.rstrip + "\n"
    end

    private def linked(doc : Doc) : String
      linked(doc.text, Path[doc.path].parent)
    end

    private def linked(text : String, folder : Path) : String
      text.gsub(PATTERN_LINK) do |link, found|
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

    private def command_for(target : String, folder : Path) : String?
      return if target.starts_with?('#') || target.includes?("://")

      path = (folder / target.split('#').first).normalize.to_posix.to_s
      topic = topic_at(path) || return
      name = topic.name
      if @agent && topic.agent && topic.human.try(&.path) == path
        anchor = target.partition('#')[2]
        if Help.agent_section(name, anchor)
          return "'#{COMMAND_NAME} #{name}#{SUBTOPIC_SEPARATOR}#{Help.section_key(anchor)}'"
        end
        return unless path == TOPICS_INDEX

        name = "<topic>"
      end

      "'#{COMMAND_NAME} #{name}'"
    end

    private def topic_at(path : String) : Topic?
      TOPICS.find { |topic| topic.human.try(&.path) == path || topic.agent.try(&.path) == path }
    end
  end
end
