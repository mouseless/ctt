require "spec"
require "../src/ctt_prepare"
require "./contract_samples"

module DefaultsContract
  record Item, written : String, type : String

  def self.items : Array(Item)
    ContractSamples.literals.flat_map do |literal|
      written = ContractSamples.written(literal)
      type = ContractSamples.type_of(literal)

      [Item.new(written, type), Item.new(%("k" #{written}), type)]
    end
  end

  def self.problems(attribute : String, rule : String? = nil) : Array(String)
    sheet = <<-CTTS
      @source schema {
        items: item*;
        item { id: string; x: #{attribute}; }
      }
      @source tree { "items": [] }
      #{rule.try { |value| "@source { item { x: #{value}; } }" }}
      CTTS

    ContractSamples.in_dir({Ctt::Project::ENTRY => sheet}) do |dir|
      Ctt::Project.new(Ctt::Project.entry_in(dir)).prepare(dir)

      [] of String
    end
  rescue error : Ctt::Error
    [error.diagnostic.problem]
  rescue errors : Ctt::Errors
    errors.errors.map(&.diagnostic.problem)
  end
end

describe "Defaults contract" do
  items = DefaultsContract.items
  sequences = items.map { |item| [item] } + items.flat_map { |first| items.map { |second| [first, second] } }

  sequences.each do |sequence|
    literals = sequence.map_with_index { |item, index| item.written.sub(%("k"), %("k#{index}")) }.join(", ")
    type = sequence.first.type

    Ctt::Attributes::Collection.values.each do |collection|
      next if collection.single?

      suffix = ContractSamples.suffix(collection)
      it "refuses x: #{literals}#{suffix} as a rule's x: #{literals} on #{type}#{suffix}" do
        expected = DefaultsContract.problems("#{type}#{suffix}", literals)
        DefaultsContract.problems("#{literals}#{suffix}").should eq(expected)
      end
    end
  end
end
