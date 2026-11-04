require "../src/bake"

# inspect, with and without misses, on the run benchmark's largest case: 11,000 members,
# 10,000 rules, every rule adding the same annotation.
SCHEMA = File.expand_path("#{__DIR__}/../../specs/model.schema.json")
TYPES  =  1_000
RULES  = 10_000

def model_json : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          TYPES.times do |type|
            json.object do
              json.field("name", "Type#{type}")
              json.field("$annotations") { json.object { json.field("entity", true) } } if type.even?
              json.field("methods") { json.array { 10.times { |method| json.object { json.field("name", "Method#{method}") } } } }
            end
          end
        end
      end
    end
  end
end

folder = Path[File.tempname("bake-bench")]
Dir.mkdir_p(folder)
File.write(folder / "model.json", model_json)
File.write(folder / "main.bake", String.build do |io|
  io << %(define metamodel { src: "#{SCHEMA}"; }\ndefine model { src: "./model.json"; }\n\n)
  io << "define annotation {\n  entity { target: type; }\n  dangerous { target: method; }\n}\n\nannotations {\n"
  RULES.times { |index| io << "  type.entity#type#{index % TYPES} method#method#{index % 10} { add: dangerous; }\n" }
  io << "}\n"
end)

def measure(label : String, & : -> String) : Nil
  started = Time.instant
  lines = yield.count('\n') + 1
  printf "%-50s %9.2f ms  %7d lines\n", label, (Time.instant - started).total_milliseconds, lines
end

project = Bake::Project.new((folder / "main.bake").to_s)
prepared = project.prepare(folder.to_s)
result = project.run(prepared, traced: true)
text = Bake::Output::AnswerText.new

def question(selector : String, misses = false) : Bake::Output::Question
  Bake::Output::Question.new(Bake::Baking::Result::ANNOTATIONS, selector, misses: misses)
end

{
  {"type#type4 method#method4", false},
  {"method", false},
  {"type#type1 method#method1::dangerous", true},
  {"type#type3::dangerous", true},
  {"type#type1", true},
}.each do |selector, misses|
  measure("inspect annotations '#{selector}'#{" --misses" if misses}") { text.render(result.inspect(question(selector, misses))) }
end
