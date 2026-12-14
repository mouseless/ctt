require "file_utils"
require "../src/ctt_cli"

METHODS    =  8
GROUPS     =  3
PROPERTIES = 10
LISTS      =  2
COMPONENTS = METHODS + GROUPS * (1 + PROPERTIES) + LISTS

TARGET_SOURCE_SCHEMA = <<-JSON
  {
    "required": ["types"],
    "properties": { "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] } },
    "$defs": {
      "Type": {
        "required": ["id", "methods", "groups", "lists"],
        "properties": {
          "id": { "type": "string" },
          "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
          "groups": { "type": "array", "items": { "$ref": "#/$defs/Group" }, "default": [] },
          "lists": { "type": "array", "items": { "$ref": "#/$defs/List" }, "default": [] }
        }
      },
      "Method": { "required": ["id"], "properties": { "id": { "type": "string" } } },
      "Group": {
        "required": ["id", "properties"],
        "properties": {
          "id": { "type": "string" },
          "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] }
        }
      },
      "Property": {
        "required": ["id", "kind"],
        "properties": { "id": { "type": "string" }, "kind": { "type": "string" } }
      },
      "List": { "required": ["id"], "properties": { "id": { "type": "string" } } }
    }
  }
  JSON

TARGET_SCHEMA_BLOCK = <<-CTTS
  @target schema {
    pages: page*;

    page {
      title: string?;
      actions: button*;
      panels: panel*;
      tables: data-table*;
    }

    panel {
      title: string?;
      texts: text-display*;
      numbers: number-display*;
    }

    button { label: string?; }
    data-table { title: string?; }
    text-display { label: string?; }
    number-display { label: string?; }
  }
  CTTS

TARGET_MAP = <<-CTTS
  @map {
    :root { pages: select(type); }

    page {
      actions: select(> method);
      panels: select(> group);
      tables: select(> list);
    }

    panel {
      texts: select(> property[kind="text"]);
      numbers: select(> property[kind="number"]);
    }
  }
  CTTS

TARGET_AUTO = <<-CTTS
  @target {
    :root { pages: auto; }
    page { actions: auto; panels: auto; tables: auto; }
    panel { texts: auto; numbers: auto; }
  }
  CTTS

TARGET_GIVEN = <<-CTTS
  @target {
    page { title: "Page"; }
    button { label: "Button"; }
    panel { title: "Panel"; }
    data-table { title: "Table"; }
    text-display { label: "Text"; }
    number-display { label: "Number"; }
  }
  CTTS

TARGET_BUILT = <<-CTTS
  @target {
    page::actions { content: button { label: "Button"; }; }
    page::panels { content: panel { title: "Panel"; }; }
    page::tables { content: data-table { title: "Table"; }; }
    panel::texts { content: text-display { label: "Text"; }; }
    panel::numbers { content: number-display { label: "Number"; }; }
  }
  CTTS

TARGET_FILTERED = <<-CTTS
  @target { page::actions(#method0) { content: button { label: "First"; }; } }
  CTTS

TARGET_VALUES = <<-CTTS
  @target schema {
    page { names: string*; }
    panel { names: string*; }
  }

  @map {
    page { names: select(> method::id); }
    panel { names: select(> property::id); }
  }

  @target {
    page::names { content: content(); }
    panel::names { content: content(); }
  }
  CTTS

TARGET_SHAPES = {
  "auto implied"    => {"", 0},
  "auto written"    => {TARGET_AUTO, 0},
  "values given"    => {TARGET_GIVEN, 0},
  "nodes built"     => {TARGET_BUILT, 0},
  "nodes filtered"  => {TARGET_FILTERED, 0},
  "values attached" => {TARGET_VALUES, METHODS + GROUPS * PROPERTIES},
}

def ids(json : JSON::Builder, key : String, id : String, count : Int32) : Nil
  json.field(key) { json.array { count.times { |index| json.object { json.field("id", "#{id}#{index}") } } } }
end

def groups(json : JSON::Builder) : Nil
  json.field("groups") do
    json.array do
      GROUPS.times do |group|
        json.object do
          json.field("id", "Group#{group}")
          json.field("properties") do
            json.array do
              PROPERTIES.times do |property|
                json.object do
                  json.field("id", "Property#{property}")
                  json.field("kind", property.even? ? "text" : "number")
                end
              end
            end
          end
        end
      end
    end
  end
end

def target_tree_json(types : Int32) : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          types.times do |type|
            json.object do
              json.field("id", "Type#{type}")
              ids(json, "methods", "Method", METHODS)
              groups(json)
              ids(json, "lists", "List", LISTS)
            end
          end
        end
      end
    end
  end
end

def target_sheet(target_rules : String) : String
  String.build do |io|
    io << %(@import source { schema: "./schema.json"; tree: "./tree.json"; }\n\n)
    io << TARGET_SCHEMA_BLOCK << "\n\n" << TARGET_MAP << "\n\n" << target_rules
  end
end
