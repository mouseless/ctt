require "../src/bake"

# --why and --why-not on the run benchmark's largest case: 11,000 members,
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
              json.field("annotations") { json.array { json.object { json.field("name", "Entity") } if type.even? } }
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
  RULES.times { |index| io << "  :type.entity#type#{index % TYPES} :method#method#{index % 10} { add: dangerous; }\n" }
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
measure("inspect ':type#type4 :method#method4' --why") { result.why(":type#type4 :method#method4") }
measure("inspect ':method' --why") { result.why(":method") }
measure("inspect ':type#type1 :method#method1' dangerous --why-not") { result.why_not(":type#type1 :method#method1", "dangerous") }
measure("inspect ':type#type3' dangerous --why-not") { result.why_not(":type#type3", "dangerous") }
measure("inspect ':type#type1' --why-not") { result.why_not(":type#type1") }
