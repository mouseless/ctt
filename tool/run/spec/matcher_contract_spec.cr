require "spec"
require "../src/ctt_run"
require "../../prepare/spec/contract_samples"

module MatcherContract
  ATTRIBUTE = "x"

  ABOVE_LITERALS = Ctt::Trees::Value.new(100_i64)

  def self.nodes(
    held : String, data_type : Ctt::Attributes::DataType, collection : Ctt::Attributes::Collection,
  ) : Array(Ctt::Trees::Node)
    samples = ContractSamples.literals.flat_map do |literal|
      [ContractSamples.json(literal).to_value, Ctt::Trees::Value.new(literal.text)]
    end
    samples += [data_type.empty, ABOVE_LITERALS].compact
    items = samples.uniq.select { |sample| data_type.takes_written?(sample) }.map_with_index do |sample, index|
      %({ "id": "N#{index}", "#{ATTRIBUTE}": #{ContractSamples.wrapped(collection, sample.to_json)} })
    end
    items << %({ "id": "Missing" })
    items << %({ "id": "Empty", "#{ATTRIBUTE}": #{collection.list? ? "[]" : "{}"} }) unless collection.single?
    sheet = <<-CTTS
      @source schema {
        items: item*;
        item { id: string; #{ATTRIBUTE}: #{held}#{ContractSamples.suffix(collection)}; }
      }
      @source tree { "items": [#{items.join(", ")}] }
      CTTS

    ContractSamples.in_dir({Ctt::Project::ENTRY => sheet}) do |dir|
      result = Ctt::Project.new(Ctt::Project.entry_in(dir)).run(dir)

      nodes = result.source.roots.flat_map { |root| [root] + root.descendants }
      nodes.select { |node| node.node_type.keyword == "item" }
    end
  end
end

describe "Matcher contract" do
  Ctt::Schemas::Schema::TYPE_PRIMITIVES.each do |type|
    data_type = Ctt::Attributes::DataType.named(type).not_nil!

    Ctt::Attributes::AttributeType.values.each do |attribute_type|
      held = ContractSamples.held(attribute_type, type) || next

      Ctt::Attributes::Collection.values.each do |collection|
        it "agrees with the run on #{MatcherContract::ATTRIBUTE}: #{held}#{ContractSamples.suffix(collection)}" do
          nodes = MatcherContract.nodes(held, data_type, collection)
          attribute = nodes.first.node_type.attribute_named(MatcherContract::ATTRIBUTE).not_nil!

          Ctt::Selectors::AttributeMatcher.values.each do |matcher|
            ContractSamples.operands.each do |operand|
              selector = Ctt::Selectors::AttributeSelector.new(
                MatcherContract::ATTRIBUTE,
                ContractSamples::POSITION,
                matcher,
                operand,
              )
              matched = nodes.any? { |node| selector.matches?(node) }
              refused = !Ctt::Selectors::MatcherCheck.new(attribute, data_type, matcher, operand).mismatch.nil?

              {selector.to_s, refused}.should eq({selector.to_s, !matched})
            end
          end
        end
      end
    end
  end
end
