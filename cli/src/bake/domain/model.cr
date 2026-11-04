module Bake::Domain
  # The run's data: the JSON as read, defaults filled in, its members found
  # through the metamodel's kinds and children.
  class Model
    getter json : Hash(String, JSON::Any)
    getter roots : Array(Member)
    # Every member, owners before their children.
    getter members : Array(Member)
    # The file the model came from, for errors about its data.
    property source = ""
    # What read it, so it can be read again as a copy.
    property metamodel : Metamodel? = nil

    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Member))
      @members = roots.flat_map(&.self_and_descendants)
      @members.each_with_index { |member, index| member.index = index }
      resolve_references
    end

    # A reference names a member's path, as the model writes it; one naming
    # two members (overloads) is an error, one naming nothing stays
    # unresolved.
    private def resolve_references : Nil
      by_id = members.group_by(&.path)
      members.each do |member|
        member.kind.references.each_key do |field|
          id = member.json[field]?.try(&.as_s?) || next
          found = by_id[id]? || next
          raise AmbiguousReferenceError.new(id, found.size) if found.size > 1

          member.references[Names.id(field)] = found.first
        end
      end
    end

    def self.empty : Model
      new({} of String => JSON::Any, [] of Member)
    end

    def self.read(text : String, shown : String, metamodel : Metamodel) : Model
      from_json(JSON.parse(text), metamodel)
    rescue error : JSON::ParseException
      raise Diagnostics::InvalidJsonError.new(Position.new(shown, error.line_number, error.column_number), error.message.to_s)
    rescue error : ArgumentError
      raise Diagnostics::ModelError.new(shown, error.message.to_s)
    end

    def self.from_json(json : JSON::Any, metamodel : Metamodel) : Model
      root = json.as_h
      fill(root, metamodel.root)
      new(root, children(root, metamodel.root, metamodel, nil)).tap(&.metamodel=(metamodel))
    end

    # The model as it stands, read again: the same members at the same
    # indexes, sharing nothing.
    def copy : Model
      read = metamodel || return Model.empty

      Model.from_json(JSON.parse(json.to_json), read).tap(&.source=(source))
    end

    private def self.member(kind : Kind, json : JSON::Any, metamodel : Metamodel, owner : Member?) : Member
      object = json.as_h
      unless object[Member::NAME]?.try(&.as_s?)
        raise UnnamedMemberError.new(kind.keyword)
      end

      fill(object, kind)
      member = Member.new(kind, object, owner)
      member.children.concat(children(object, kind, metamodel, member))

      member
    end

    private def self.children(object : Hash(String, JSON::Any), kind : Kind, metamodel : Metamodel, owner : Member?) : Array(Member)
      kind.children.flat_map do |field, child|
        items = object[field]?.try(&.as_a?) || [] of JSON::Any
        items.map { |item| member(metamodel.kinds[child], item, metamodel, owner) }
      end
    end

    # Each default is copied, so no two members share an array.
    private def self.fill(object : Hash(String, JSON::Any), kind : Kind) : Nil
      kind.defaults.each { |field, value| object[field] ||= JSON.parse(value.to_json) }
    end

    # The model as exported: annotations back in the model's shape.
    def to_json_any : JSON::Any
      members.each(&.finish)
      JSON::Any.new(json)
    end
  end
end
