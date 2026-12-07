require "file_utils"

module ContractSamples
  POSITION = Ctt::Position.new("main.ctts", 1, 1)

  def self.texts(kind : Ctt::Syntax::ValueKind) : Array(String)
    case kind
    in .text?                                                    then ["a", "3"]
    in .number?                                                  then ["3", "2.5"]
    in .boolean?                                                 then ["true", "false"]
    in .name?, .none?, .empty?, .call?, .block?, .entry?, .json? then [] of String
    end
  end

  def self.literals : Array(Ctt::Syntax::Value)
    Ctt::Syntax::ValueKind.values.flat_map do |kind|
      texts(kind).map { |text| Ctt::Syntax::Value.new(kind, text, POSITION) }
    end
  end

  def self.operands : Array(Ctt::Syntax::Value)
    literals + [
      Ctt::Syntax::Value.new(Ctt::Syntax::ValueKind::None, Ctt::Syntax::Value::WORD_NONE, POSITION),
      Ctt::Syntax::Value.new(Ctt::Syntax::ValueKind::Empty, "empty", POSITION),
    ]
  end

  def self.written(literal : Ctt::Syntax::Value) : String
    literal.to_value.to_json
  end

  def self.json(literal : Ctt::Syntax::Value) : JSON::Any
    JSON.parse(written(literal))
  end

  def self.type_of(literal : Ctt::Syntax::Value) : String
    Ctt::Attributes::DataType.literal(literal.kind).not_nil!.name
  end

  def self.held(attribute_type : Ctt::Attributes::AttributeType, inner : String) : String?
    case attribute_type
    in .data_type?        then inner
    in .mark?             then "mark(#{inner})"
    in .node_type?, .ref? then nil
    end
  end

  def self.suffix(collection : Ctt::Attributes::Collection) : String
    case collection
    in .single? then "?"
    in .list?   then "*"
    in .hash?   then "#"
    end
  end

  def self.wrapped(collection : Ctt::Attributes::Collection, json : String) : String
    case collection
    in .single? then json
    in .list?   then "[#{json}]"
    in .hash?   then %({"k": #{json}})
    end
  end

  def self.in_dir(files : Hash(String, String), & : String -> T) : T forall T
    dir = File.tempname("contract")
    Dir.mkdir_p(dir)
    files.each { |name, text| File.write(File.join(dir, name), text) }

    yield dir
  ensure
    dir.try { |path| FileUtils.rm_rf(path) }
  end
end
