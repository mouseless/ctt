require "./spec_helper"

INSPECT_CASE = Path[__DIR__].parent.parent / "specs" / "98-output" / "004-mark-notes"

def inspected(selector : String, limit : Int32) : Bake::Output::Answer
  question = Bake::Output::Question.new(Bake::Baking::Result::SOURCE, selector, misses: true)

  result = Bake::Project.new((INSPECT_CASE / "main.bake").to_s).run(relative_to: INSPECT_CASE.to_s, traced: true)
  result.inspect(question, limit: limit)
end

describe "bake inspect's limit" do
  it "stops an answer at its limit of lines, a rule's messages not counted, and says so" do
    actual = Bake::Output::AnswerText.new.render(inspected("child::dangerous", 2))

    actual.should eq(<<-TEXT)
      child Order.Delete
      + dangerous
          M±B+0000 +++ node.entity child#delete -> main.bake:39:3
                       i deleting an entity's child can't be undone
      child Order.Cancel
      - dangerous
          M±B+0000 ... node.entity child#delete -> main.bake:39:3
                       i deleting an entity's child can't be undone
                       ! expected ID to be #delete but it is #cancel
      (stopped at 2 lines; narrow the selector or raise --limit)
      TEXT
  end

  it "says in JSON whether it stopped" do
    cut = JSON.parse(JSON.build { |json| Bake::Output::AnswerJson.new(json).write(inspected("child::dangerous", 2)) })
    whole = JSON.parse(
      JSON.build { |json| Bake::Output::AnswerJson.new(json).write(inspected("child::dangerous", 1000)) },
    )

    {cut["truncated"], cut["nodes"].as_a.size}.should eq({true, 2})
    {whole["truncated"]?, whole["nodes"].as_a.size}.should eq({nil, 3})
  end
end
