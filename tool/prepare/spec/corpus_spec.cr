require "spec"
require "../src/ctt_prepare"

SPECS = Path[__DIR__].parent.parent.parent / "lang" / "specs"
CASES = Dir.glob((SPECS / "**" / Ctt::Project::ENTRY).to_posix.to_s).map { |entry| Path[entry].parent }.sort!

describe "Prepare" do
  CASES.each do |dir|
    it "prepares #{dir.relative_to(SPECS).to_posix}, or says why it can't" do
      project = Ctt::Project.new(Ctt::Project.entry_in(dir.to_s))

      outcome = begin
        project.prepare(dir.to_s)
      rescue error : Ctt::Error
        [error.diagnostic]
      rescue errors : Ctt::Errors
        errors.errors.map(&.diagnostic)
      end

      (outcome.is_a?(Ctt::Prepared) || !outcome.empty?).should be_true
    end
  end
end
