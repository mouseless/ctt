require "./trees/tree_pair"

module Ctt
  record Prepared,
    program : Transforming::Program,
    source : Trees::Tree,
    target : Trees::Tree,
    exports : Array(Exports::ExportEntry),
    sheet_count : Int32 do
    include Trees::TreePair
  end

  class Prepare
    @errors = [] of Error
    @started : Time::Instant
    @bundle : Sheets::Bundle
    @settings : Config::Settings
    @base : Path

    def initialize(@project : Project, relative_to : String, @with_tree : Bool)
      @started = Time.instant
      @bundle = Sheets::Bundle.load(@project.entry, relative_to, @project.libs)
      Errors.fail(@bundle.errors, @bundle.warnings)
      @settings = Config::Settings.new(@bundle.settings, Path[@project.entry].expand.parent)
      @base = Path[relative_to].expand
    end

    def execute : Prepared
      source = load_tree(Trees::TreeName::Source.new)
      target = load_tree(Trees::TreeName::Target.new)
      Errors.fail(@errors)
      source_schema, source_tree = source.not_nil!
      target_schema, target_tree = target.not_nil!
      exports = Exports::ExportEntry.all(@bundle.exports, @settings.out_dir)
      compiler = Transforming::Compiler.new(
        @bundle,
        source_schema,
        Layers::Matrix.new(@bundle.layers),
        configured,
        target_schema,
      )
      program = compiler.compile
      @project.timings[Project::STAGE_PARSE] = @bundle.parse_time
      @project.timings[Project::STAGE_PREPARE] = Time.instant - @started - @bundle.parse_time
      Errors.fail(@settings.errors + compiler.errors, program.warnings)

      Prepared.new(program, source_tree, target_tree, exports, @bundle.sheet_count)
    end

    private def load_tree(name : Trees::TreeName) : {Schemas::Schema?, Trees::Tree}?
      inputs = Imports::TreeInputs.new(name, @bundle.inputs(name), @base, @project.libs, name.id_key(@settings))
      inputs.load(@with_tree)
    rescue error : Error
      @errors << error

      nil
    rescue failure : Errors
      @errors.concat(failure.errors)

      nil
    end

    private def configured : Hash(String, Syntax::CustomAttribute)
      @bundle.custom_attributes.to_h { |custom| {custom.name, custom} }
    end
  end
end
