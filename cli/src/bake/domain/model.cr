module Bake::Domain
  class Model
    TYPES       = "types"
    WHERE       = / at line \d+, column \d+\z/
    NAME        = "name"
    ANNOTATIONS = "annotations"

    CHILDREN = {
      MemberKind::Type   => {"properties" => MemberKind::Property, "methods" => MemberKind::Method},
      MemberKind::Method => {"parameters" => MemberKind::Parameter},
    }

    getter types : Array(Member)

    def initialize(@types : Array(Member))
    end

    def self.read(path : Path, shown : String) : Model
      from_json(JSON.parse(File.read(path)))
    rescue error : JSON::ParseException
      raise Diagnostics::SheetError.new(Position.new(shown, error.line_number, error.column_number), error.message.to_s.sub(WHERE, ""))
    rescue error : ArgumentError
      raise Diagnostics::ModelError.new(shown, error.message.to_s)
    end

    def self.from_json(json : JSON::Any) : Model
      new(items(json, TYPES).map { |type| member(MemberKind::Type, type, nil) })
    end

    private def self.member(kind : MemberKind, json : JSON::Any, owner : Member?) : Member
      name = json[NAME]?.try(&.as_s?) || raise ArgumentError.new("every #{kind.keyword} needs a name")
      member = Member.new(kind, name, owner)
      items(json, ANNOTATIONS).each { |item| member.annotations << Annotation.new(item[NAME].as_s) }
      children_of(kind).each do |key, child_kind|
        items(json, key).each { |child| member.children << member(child_kind, child, member) }
      end

      member
    end

    private def self.items(json : JSON::Any, key : String) : Array(JSON::Any)
      json[key]?.try(&.as_a?) || [] of JSON::Any
    end

    def self.children_of(kind : MemberKind) : Hash(String, MemberKind)
      CHILDREN[kind]? || {} of String => MemberKind
    end

    def members : Array(Member)
      types.flat_map(&.self_and_descendants)
    end

    def to_json_any : JSON::Any
      JSON.parse(JSON.build do |json|
        json.object do
          json.field(TYPES) { json.array { types.each { |type| write(json, type) } } }
        end
      end)
    end

    private def write(json : JSON::Builder, member : Member) : Nil
      json.object do
        json.field NAME, member.name
        json.field(ANNOTATIONS) do
          json.array { member.annotations.each { |existing| json.object { json.field NAME, existing.name } } }
        end
        Model.children_of(member.kind).each do |key, child_kind|
          json.field(key) do
            json.array { member.children.select { |child| child.kind == child_kind }.each { |child| write(json, child) } }
          end
        end
      end
    end
  end
end
