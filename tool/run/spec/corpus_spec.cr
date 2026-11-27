require "spec"
require "../src/ctt_run"

SPECS = Path[__DIR__].parent.parent.parent / "lang" / "specs"
CASES = Dir.glob((SPECS / "**" / Ctt::Project::ENTRY).to_posix.to_s).map { |entry| Path[entry].parent }.sort!

describe "Run" do
  CASES.each do |dir|
    it "runs #{dir.relative_to(SPECS).to_posix}, or says why it can't" do
      project = Ctt::Project.new(Ctt::Project.entry_in(dir.to_s))

      outcome = begin
        project.run(dir.to_s, traced: true).tap(&.checks.check)
      rescue error : Ctt::Error
        [error.diagnostic]
      rescue errors : Ctt::Errors
        errors.errors.map(&.diagnostic)
      end

      (outcome.is_a?(Ctt::Transforming::Result) || !outcome.empty?).should be_true
    end
  end
end
