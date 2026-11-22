require "./spec_helper"

# Every built function's argument count, run per function from the
# registry, so a new function is checked as soon as it's built.
BUILT_FUNCTIONS = Ctt::Functions::LISTS.keys + Ctt::Functions::NODES.keys + Ctt::Functions::VALUES.keys

def call_with(name : String, count : Int32) : Ctt::Syntax::Value
  position = Ctt::Position.new("main.ctts", 1, 1)
  args = Array.new(count) { Ctt::Syntax::Value.new(Ctt::Syntax::ValueKind::Text, "x", position) }

  Ctt::Syntax::Value.new(Ctt::Syntax::ValueKind::Call, name, position, args)
end

def count_fails(name : String, count : Int32) : Nil
  error = expect_raises(Ctt::Functions::ArgumentCountError) do
    Ctt::Functions.check_count(call_with(name, count), Ctt::Functions[name])
  end

  error.message.to_s.should contain("'#{name}()' takes ")
end

describe "Function argument counts" do
  BUILT_FUNCTIONS.each do |name|
    it "#{name}() takes its count, and fails outside it" do
      arguments = Ctt::Functions[name].arguments
      most = arguments.end == Ctt::Functions::Function::MANY ? arguments.begin + 10 : arguments.end

      Ctt::Functions.check_count(call_with(name, arguments.begin), Ctt::Functions[name])
      Ctt::Functions.check_count(call_with(name, most), Ctt::Functions[name])
      count_fails(name, arguments.begin - 1) if arguments.begin > 0
      count_fails(name, most + 1) unless arguments.end == Ctt::Functions::Function::MANY
    end
  end
end
