require "file_utils"
require "../src/ctt_cli"

module CoverageBench
  extend self

  COVERAGE_SOURCE = Path[__DIR__].parent.parent.parent / "misc" / "evals" / "baked-coverage"
  COVERAGE_COPIES = [4, 17]
  COVERAGE_PER    = 5
  COVERAGE_RUNS   = %w[api ui]
  COPIES_SHEET    = "coverage_copies"

  class CoverageModel
    SHAPES = {
      "entity"    => {"methods" => COVERAGE_PER, "properties" => COVERAGE_PER},
      "query"     => {"methods" => COVERAGE_PER},
      "record"    => {"properties" => 4},
      "transient" => {"methods" => COVERAGE_PER, "properties" => COVERAGE_PER},
      "singleton" => {"methods" => COVERAGE_PER},
    }

    @model : JSON::Any
    @playground : JSON::Any
    @children : Array(JSON::Any)
    @pools : Hash(String, Array(JSON::Any))
    @system_parsable : JSON::Any
    @parsable_template : String

    def initialize(text : String, @copies : Int32)
      @model = JSON.parse(text)
      baked = list(@model, "namespaces").find! { |space| space["name"] == "Baked" }
      @playground = list(baked, "namespaces").find! { |space| space["name"] == "Playground" }
      @children = list(@playground, "namespaces").dup
      everything = types(list(@playground, "namespaces"))
      @pools = {
        "methods"    => everything.reject { |type| record?(type) }.flat_map { |type| instance_methods(type) },
        "properties" => everything.flat_map { |type| list(type, "properties") },
      }
      @system_parsable = find(list(@model, "namespaces"), "IParsable<Baked.Business.Id>").not_nil!
      @parsable_template = list(@system_parsable, "types")
        .find! { |type| type["name"] == "IParsable<Baked.Business.Id>" }
        .to_json
    end

    def scaled : String
      (2..@copies).each do |copy|
        @children.each do |child|
          made = JSON.parse(renamed(child.to_json, copy))
          made.as_h["name"] = JSON::Any.new("#{child["name"].as_s}#{copy}")
          pad(made, "Baked/Playground")
          list(@playground, "namespaces") << made
        end
      end
      outside(list(@model, "namespaces"))
      copied(list(@model, "types"), always: true)

      @model.to_json
    end

    def count : Int32
      counted(list(@model, "namespaces")) + list(@model, "types").size
    end

    private def counted(spaces : Array(JSON::Any)) : Int32
      spaces.sum { |space| list(space, "types").size + counted(list(space, "namespaces")) }
    end

    private def list(node : JSON::Any, key : String) : Array(JSON::Any)
      node[key]?.try(&.as_a) || [] of JSON::Any
    end

    private def held(node : JSON::Any, key : String) : Array(JSON::Any)
      hash = node.as_h
      hash[key] = JSON::Any.new([] of JSON::Any) unless hash.has_key?(key)

      hash[key].as_a
    end

    private def flag?(node : JSON::Any, key : String) : Bool
      node[key]?.try(&.raw) == true
    end

    private def types(spaces : Array(JSON::Any)) : Array(JSON::Any)
      spaces.flat_map { |space| list(space, "types") + types(list(space, "namespaces")) }
    end

    private def instance_methods(type : JSON::Any) : Array(JSON::Any)
      list(type, "methods").reject { |method| flag?(method, "isStatic") }
    end

    private def record?(type : JSON::Any) : Bool
      list(type, "methods").any? { |method| method["name"] == "<Clone>$" }
    end

    private def constructor(type : JSON::Any) : String
      list(type, "constructors").flat_map do |built|
        list(built, "parameters").map { |parameter| parameter["parameterType"]?.try(&.as_s) || "" }
      end.join(" ")
    end

    private def kind(type : JSON::Any) : String?
      return if %w[isEnum isInterface isAbstract isGenericTypeDefinition].any? { |key| flag?(type, key) }
      return if !flag?(type, "isClass") || type["name"].as_s.ends_with?(']') || type["name"].as_s.ends_with?('?')
      return "entity" if constructor(type).includes?("IEntityContext<")
      return "query" if constructor(type).includes?("IQueryContext<")
      return "record" if record?(type)

      list(type, "properties").empty? ? "singleton" : "transient"
    end

    private def find(spaces : Array(JSON::Any), name : String) : JSON::Any?
      spaces.each do |space|
        return space if list(space, "types").any? { |type| type["name"] == name }
        found = find(list(space, "namespaces"), name)
        return found if found
      end
    end

    private def exception(of : String) : JSON::Any
      JSON.parse({
        name: "#{of}NotFoundException", isPublic: true, isClass: true, isSealed: true,
        baseType: "object", baseTypes: ["object"], interfaces: [] of String,
        constructors: [{isPublic: true, parameters: [{name: "id", parameterType: "Baked/Business/Id"}]}],
        properties: [] of String, methods: [] of String,
      }.to_json)
    end

    private def identifier(name : String, at : String) : JSON::Any
      dotted = at.gsub('/', '.')
      held(@system_parsable, "types") << JSON.parse(@parsable_template.gsub("Baked.Business.Id", dotted))
      text = [{name: "s", parameterType: "string"}]
      methods = [
        member("Parse", at, at, text, static: true),
        member("TryParse", "bool", at, text, static: true),
        member("ToString", "string", at),
        member("Equals", "bool", at, [{name: "other", parameterType: at}]),
        member("GetHashCode", "int", at),
      ]
      made = JSON.parse({
        name: name, isPublic: true, isValueType: true, isSealed: true,
        interfaces: ["System/IParsable<#{dotted}>", "System/IParsable<TSelf>"],
        properties: [{name: "Value", propertyType: "string", isPublic: true}],
      }.to_json)
      made.as_h["methods"] = JSON::Any.new(methods)

      made
    end

    private def member(
      name : String,
      returned : String,
      at : String,
      parameters = [] of NamedTuple(name: String, parameterType: String),
      static : Bool = false,
    ) : JSON::Any
      made = JSON.parse({name: name, isPublic: true, returnType: returned, declaringType: at}.to_json)
      made.as_h["isStatic"] = JSON::Any.new(true) if static
      made.as_h["parameters"] = JSON.parse(parameters.to_json)

      made
    end

    private def pad(space : JSON::Any, path : String) : Nil
      here = "#{path}/#{space["name"].as_s}"
      list(space, "namespaces").each { |inner| pad(inner, here) }
      added = [] of JSON::Any
      list(space, "types").each do |type|
        kind = kind(type)
        shape = kind.try { |found| SHAPES[found] } || next
        name = type["name"].as_s
        if kind == "entity"
          added << exception(name)
          added << identifier("#{name}Code", "#{here}/#{name}Code")
        end
        shape.each { |key, size| fill(type, key, size, "#{here}/#{name}") }
      end
      held(space, "types").concat(added)
    end

    private def fill(type : JSON::Any, key : String, size : Int32, at : String) : Nil
      items = held(type, key)
      own = items.reject { |item| item["name"].as_s.starts_with?('<') }
      own = @pools[key] if own.empty?
      index = 0
      while items.size < size
        item = JSON.parse(own[index % own.size].to_json)
        item.as_h["name"] = JSON::Any.new("#{item["name"].as_s}X#{index}")
        item.as_h["declaringType"] = JSON::Any.new(at) if item.as_h.has_key?("declaringType")
        items << item
        index += 1
      end
    end

    private def pattern(old : String) : Regex
      /(Playground[.\/])#{Regex.escape(old)}(?=[.\/<>,"\]\[ ])/
    end

    private def renamed(text : String, copy : Int32) : String
      @children.reduce(text) do |current, child|
        old = child["name"].as_s
        current.gsub(pattern(old)) { "#{$1}#{old}#{copy}" }
      end
    end

    private def outside(spaces : Array(JSON::Any)) : Nil
      spaces.each do |space|
        next if space.as_h.same?(@playground.as_h)

        copied(list(space, "types"), always: false)
        outside(list(space, "namespaces"))
      end
    end

    private def copied(types : Array(JSON::Any), always : Bool) : Nil
      types.dup.each do |type|
        text = type.to_json
        next unless always ? text.includes?("Playground") : %w[Playground. Playground/].any? { |at| text.includes?(at) }

        (2..@copies).each do |copy|
          result = renamed(text, copy)
          types << JSON.parse(result) if always || result != text
        end
      end
    end
  end

  def run : Nil
    COVERAGE_COPIES.each { |copies| run(copies) }
  end

  private def run(copies : Int32) : Nil
    folder = Path[File.tempname("cttt-bench")]
    FileUtils.cp_r(COVERAGE_SOURCE.to_s, folder.to_s)
    model = CoverageModel.new(File.read(folder / "api" / "model.json"), copies)
    File.write(folder / "api" / "model.json", model.scaled)
    FileUtils.cp("#{__DIR__}/#{COPIES_SHEET}.ctts", (folder / "ui").to_s)
    File.write(folder / "ui" / Ctt::Project::ENTRY, %(\n@require "./#{COPIES_SHEET}";\n), mode: "a")

    COVERAGE_RUNS.each { |name| time(name, folder / name, model.count) }
  ensure
    FileUtils.rm_rf(folder.to_s) if folder
  end

  private def time(name : String, folder : Path, types : Int32) : Nil
    project = Ctt::Project.new((folder / Ctt::Project::ENTRY).to_s)
    runs = 3
    elapsed = Hash(String, Time::Span).new(Time::Span.zero)
    runs.times do
      GC.collect
      prepared = project.prepare(folder.to_s)
      result = project.run(prepared)
      project.timings.each { |stage, span| elapsed[stage] += span }
      elapsed["write"] += Time.measure { write(result.files, prepared.out_dir) }
    end

    printf "%6d types  coverage %-5s  total %9.2f ms  %s\n", types, name,
      (elapsed.values.sum / runs).total_milliseconds,
      elapsed.join("  ") { |stage, span| "%s %9.2f ms" % {stage, (span / runs).total_milliseconds} }
  end

  private def write(files : Array(Ctt::Exports::ExportFile), out_dir : Path) : Nil
    files.each do |file|
      path = out_dir / file.path
      Dir.mkdir_p(path.parent)
      File.open(path, "w") { |io| file.json.to_pretty_json(io) }
    end
  end
end
