require "spec"
require "../src/ctt_prepare"
require "./contract_samples"

module SchemaFormsContract
  record Form, block : String, file : String, required : Bool

  def self.forms(type : String) : Array(Form)
    literals = [nil] + ContractSamples.literals.select { |literal| ContractSamples.type_of(literal) == type }
    Ctt::Attributes::AttributeType.values.flat_map do |attribute_type|
      Ctt::Attributes::Collection.values.flat_map do |collection|
        requirements = collection.single? ? [true, false] : [false]
        literals.flat_map do |literal|
          requirements.compact_map { |required| form(type, attribute_type, collection, literal, required) }
        end
      end
    end
  end

  def self.form(
    type : String, attribute_type : Ctt::Attributes::AttributeType, collection : Ctt::Attributes::Collection,
    literal : Ctt::Syntax::Value?, required : Bool,
  ) : Form?
    written = literal.try { |value| ContractSamples.written(value) }
    inner = written.try { |value| collection.hash? ? %("k" #{value}) : value } || type
    held = ContractSamples.held(attribute_type, inner) || return nil
    suffix = collection.single? && required ? "" : ContractSamples.suffix(collection)

    item = %("type": "#{type}")
    item = %("$ref": "#/$defs/$Mark", #{item}) if attribute_type.mark?
    default = written.try { |value| %(, "default": #{ContractSamples.wrapped(collection, value)}) } || ""

    Form.new("#{held}#{suffix}", "{ #{container(collection, "{ #{item} }")}#{default} }", required)
  end

  def self.container(collection : Ctt::Attributes::Collection, item : String) : String
    case collection
    in .single? then item.lchop("{ ").rchop(" }")
    in .list?   then %("type": "array", "items": #{item})
    in .hash?   then %("type": "object", "additionalProperties": #{item})
    end
  end

  def self.attribute(sheet : String, file : String? = nil) : Ctt::Attributes::Attribute
    files = {Ctt::Project::ENTRY => sheet}
    file.try { |json| files["source.schema.json"] = json }

    ContractSamples.in_dir(files) do |dir|
      prepared = Ctt::Project.new(Ctt::Project.entry_in(dir)).prepare(dir)

      prepared.source.schema.node_type("item").not_nil!.attribute_named("x").not_nil!
    end
  end

  def self.shown(attribute : Ctt::Attributes::Attribute) : String
    "#{attribute.attribute_type} #{attribute.collection} #{attribute.data_type.try(&.name)} " \
    "optional=#{attribute.optional} required=#{attribute.required?} default=#{attribute.default.to_json}"
  end
end

describe "Schema forms contract" do
  Ctt::Schemas::Schema::TYPE_PRIMITIVES.each do |type|
    SchemaFormsContract.forms(type).each do |form|
      it "reads x: #{form.block} as its file's #{form.file}" do
        tree = %(@source tree { "items": [] })
        block = SchemaFormsContract.attribute(<<-CTTS)
          @source schema {
            items: item*;
            item { id: string; x: #{form.block}; }
          }
          #{tree}
          CTTS

        required = form.required ? %(, "required": ["x"]) : ""
        file = SchemaFormsContract.attribute(<<-CTTS, <<-JSON)
          @import source schema "./source.schema.json";
          #{tree}
          CTTS
          {
            "properties": { "items": { "type": "array", "items": { "$ref": "#/$defs/Item" } } },
            "$defs": {
              "Item": { "properties": { "id": { "type": "string" }, "x": #{form.file} }#{required} }
            }
          }
          JSON

        SchemaFormsContract.shown(block).should eq(SchemaFormsContract.shown(file))
      end
    end
  end
end
