EXPORT_SHEET = <<-SHEET
  @require "./sheets/exports";

  @source schema {
    parents: parent*;
    parent { id: string; flag: boolean?; }
  }

  @target schema {
    outers: outer*;
    outer { flag: boolean?; }
  }

  @source tree { "parents": [{ "id": "Exported" }] }

  @source {
    parent { flag: true; }
  }

  @map {
    :root { outers: select(parent); }
  }

  @target {
    outer { flag: true; }
  }

  SHEET

EXPORTS_SHEET = %(@export source tree "source.json";\n@export target tree "target.json";\n)

ERROR_SHEET = %(@config {\n  out-dri: "./out";\n}\n)

WARNING_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; flag: boolean?; }
  }

  @layer {
    tier {
      derived { index: after(main); }
      audit { index: after(dervied); }
    }
  }

  @source tree { "parents": [{ "id": "Plain" }] }

  @source {
    parent !audit { flag: false; }
  }

  SHEET

ERRORS_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; note: string?; rank: number?; }
  }

  @source {
    parent { note: x; }
    parent { rank: "x"; }
  }

  SHEET

EMPTY_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; aliases: string*; }
  }

  @source tree { "parents": [{ "id": "Emptied", "aliases": ["Tree"] }] }

  @source {
    parent { aliases: empty; }
  }

  SHEET

QUOTED_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; flag: boolean?; }
  }

  @source tree { "parents": [{ "id": "parents/[id]" }] }

  @source {
    parent { flag: true; }
  }

  SHEET

MARKS_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; entity: mark?; children: child*; }
    child { id: string; dangerous: mark?; }
  }

  @source tree {
    "parents": [
      { "id": "Order", "entity": true, "children": [{ "id": "Delete" }, { "id": "Cancel" }] },
      { "id": "Draft", "children": [{ "id": "Delete" }] }
    ]
  }

  @source {
    /* deleting an entity's child can't be undone */
    parent.entity child#delete { dangerous: auto; }
  }

  SHEET

VALUES_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; path: string?; texts: string#; }
  }

  @target schema {
    pages: page*;
    page { columns: column*; paths: string*; labels: string*; }
    column;
  }

  @source tree {
    "parents": [
      { "id": "Customer", "path": "customer" },
      { "id": "Order", "path": "order", "texts": { "menu": "Orders" } },
      { "id": "Product" }
    ]
  }

  @target tree { "pages": [{}] }

  @source {
    /* routes are plural */
    parent#order { path: "orders"; }
    parent#customer { path: attr(id); }
    parent#product[path] !optional { path: "products"; }
  }

  @map {
    :root { pages: select(parent#order); }
    page { columns: select(:root parent#customer); }
    page { paths: select(:root parent::path); }
    page { labels: select(:root parent#order::texts > #menu); }
  }

  @target {
    page::labels { content: "Menu"; }
  }

  SHEET

ID_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; boxes: box*; }
    box { id: string; }
  }

  @target schema {
    outers: outer*;
    outer { inners: inner*; }
    inner;
  }

  @source tree { "parents": [{ "id": "Customer", "boxes": [{ "id": "Name" }] }] }

  @map {
    :root { outers: select(parent); }
    outer { inners: select(::boxes > *); }
  }

  SHEET

REQUIRED_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; held: held?; }
    held { path: string; }
  }

  @source tree { "parents": [{ "id": "Order" }] }

  @source {
    parent { held: auto; }
  }

  SHEET

SOURCE_SCHEMA_JSON = <<-JSON
  {
    "type": "object",
    "properties": { "parents": { "type": "array", "items": { "$ref": "#/$defs/Parent" } } },
    "$defs": {
      "Parent": {
        "type": "object",
        "required": ["id"],
        "properties": { "id": { "type": "string" }, "flag": { "type": "boolean" } }
      }
    }
  }

  JSON

TARGET_SCHEMA_JSON = <<-JSON
  {
    "type": "object",
    "properties": { "outers": { "type": "array", "items": { "$ref": "#/$defs/Outer" } } },
    "$defs": {
      "Outer": { "type": "object", "properties": { "flag": { "type": "boolean" } } }
    }
  }

  JSON

MANY_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; entity: mark?; }
  }

  @source tree {
    "parents": [#{(1..25).map { |index| %({ "id": "P#{index}" }) }.join(", ")}]
  }

  @source {
    parent { entity: auto; }
  }

  SHEET

REPEATED_ERROR_SHEET = <<-SHEET
  @source schema {
    parents: parent*;
    parent { id: string; held: held?; }
    held { path: string; }
  }

  @source tree {
    "parents": [{ "id": "Order" }, { "id": "Customer" }, { "id": "Invoice" }]
  }

  @source {
    parent { held: {}; }
  }

  SHEET
