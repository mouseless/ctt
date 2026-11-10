require "./spec_helper"

INSPECT_CASE = Path[__DIR__].parent.parent / "specs" / "16-output" / "004-annotation-notes"

def inspected(selector : String, limit : Int32) : Bake::Output::Answer
  question = Bake::Output::Question.new(Bake::Baking::Result::SOURCE, selector, misses: true)

  result = Bake::Project.new((INSPECT_CASE / "main.bake").to_s).run(relative_to: INSPECT_CASE.to_s, traced: true)
  result.inspect(question, limit: limit)
end

describe "bake inspect's limit" do
  # TEMP: until its case migrates
  pending "stops an answer at its limit of lines, a rule's messages not counted, and says so" do
    actual = Bake::Output::AnswerText.new.render(inspected("parameter#id::key", 2))

    actual.should eq(<<-TEXT)
      parameter Customer.Delete.id
      + key
          M±B+0000 +++ type.entity method#delete parameter#id -> main.bake:20:3
                       i an entity's delete takes its key
      parameter Customer.Update.id
      - key
          M±B+0000 ... type.entity method#delete parameter#id -> main.bake:20:3
                       i an entity's delete takes its key
                       ! expected an owner to match method#delete but none does
      (stopped at 2 lines; narrow the selector or raise --limit)
      TEXT
  end

  pending "says in JSON whether it stopped" do # TEMP: until its case migrates
    cut = JSON.parse(JSON.build { |json| Bake::Output::AnswerJson.new(json).write(inspected("parameter#id::key", 2)) })
    whole = JSON.parse(
      JSON.build { |json| Bake::Output::AnswerJson.new(json).write(inspected("parameter#id::key", 1000)) },
    )

    {cut["truncated"], cut["members"].as_a.size}.should eq({true, 2})
    {whole["truncated"]?, whole["members"].as_a.size}.should eq({nil, 3})
  end
end
