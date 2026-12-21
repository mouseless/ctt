require "spec"
require "../src/ctt_run"
require "../../prepare/spec/contract_samples"

module KeyedLookup
  FILLERS = (1..Ctt::Selectors::Search::KEYED).join { |at| %({ "id": "filler-#{at}" }, ) }

  TREE = <<-JSON
    { "parents": [
      { "id": "hub", "label": "hub",
        "texts": { "fooBar": "a", "foo-bar": "b", "other": "c", "key7": "d" },
        "children": [#{FILLERS}{ "id": "other" }, { "id": "key7" }, { "id": "foo-bar" }] },
      { "id": "p1", "label": "key7" },
      { "id": "p2", "label": "missing" },
      { "id": "p3", "label": "other" }
    ] }
    JSON

  def self.run(rule : String) : Hash(String, String?)
    sheet = <<-CTTS
      @source schema {
        parents: parent*;
        parent {
          id: string; label: string?; texts: string#; children: child*; text: string?; kid: ref(child)?;
        }
        child { id: string; }
      }
      @source tree #{TREE}
      @source {
        parent:not(#hub) { #{rule} }
      }
      CTTS

    ContractSamples.in_dir({Ctt::Project::ENTRY => sheet}) do |dir|
      result = Ctt::Project.new(Ctt::Project.entry_in(dir)).run(dir)
      result.source.roots.reject { |node| node.id.text == "hub" }.to_h do |node|
        found = node.attribute_value("text").try(&.as_s?) || node.referenced("kid").first?.try(&.id.text)

        {node.id.text, found}
      end
    end
  end
end

describe "Keyed lookups" do
  it "finds every hash entry a loose key names, in order" do
    KeyedLookup.run(%(text: join(select(:root > parent#hub::texts > #foo-bar), "+");)).values.uniq.should eq(["a+b"])
  end

  it "finds only the hash entry an exact key writes" do
    KeyedLookup.run(%(text: join(select(:root > parent#hub::texts > #`fooBar`), "+");)).values.uniq.should eq(["a"])
  end

  it "finds every hash entry a loose key in a part names" do
    KeyedLookup.run(%(text: join(select(:root > parent#hub::texts(#foo-bar)), "+");)).values.uniq.should eq(["a+b"])
  end

  it "finds only the hash entry an exact key in a part writes" do
    KeyedLookup.run(%(text: join(select(:root > parent#hub::texts(#`fooBar`)), "+");)).values.uniq.should eq(["a"])
  end

  it "keeps a node whose own hash has an entry by key" do
    KeyedLookup.run("kid: first(select(:root > parent:has(::texts > #other) > child#key7));").values.uniq.should eq(
      ["key7"]
    )
  end

  it "drops a node whose own hash has no entry by key" do
    KeyedLookup.run("kid: first(select(:root > parent:has(::texts > #nope) > child#key7));").values.uniq.should eq(
      [nil]
    )
  end

  it "keeps a node whose own children hold one by ID" do
    KeyedLookup.run("kid: first(select(:root > parent:has(::children > #other) > child#key7));").values.uniq.should eq(
      ["key7"]
    )
  end

  it "finds the child an exact ID writes" do
    KeyedLookup.run("kid: first(select(:root > parent#hub > child#`key7`));").values.uniq.should eq(["key7"])
  end

  it "finds no child for an exact ID written in another case" do
    KeyedLookup.run("kid: first(select(:root > parent#hub > child#`Key7`));").values.uniq.should eq([nil])
  end

  it "finds the child a computed ID of the current node names" do
    KeyedLookup.run("kid: first(select(:root > parent#hub > child#(current(attr(label)))));").should eq(
      {"p1" => "key7", "p2" => nil, "p3" => "other"}
    )
  end

  it "finds the child a computed ID of literals names" do
    KeyedLookup.run(%(kid: first(select(:root > parent#hub > child#(concat("key", "7"))));)).values.uniq.should eq(
      ["key7"]
    )
  end

  it "computes an ID that reads the tested node for each candidate" do
    KeyedLookup.run("kid: last(select(:root > parent#hub > child#(attr(id))));").values.uniq.should eq(["foo-bar"])
  end
end
