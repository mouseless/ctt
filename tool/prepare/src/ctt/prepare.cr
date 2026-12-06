module Ctt
  record Prepared,
    program : Transforming::Program,
    source : Trees::Tree,
    target : Trees::Tree,
    exports : Array(Exports::ExportEntry),
    sheet_count : Int32

  class Prepare
    @errors = [] of Error
    @load_warnings = [] of Diagnostics::Diagnostic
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
      source = load_tree(Trees::TreeName::Source.new, @settings.source_id)
      target = load_tree(Trees::TreeName::Target.new, @settings.target_id)
      Errors.fail(files_first(@errors), @load_warnings)
      source_schema, source_tree = source.not_nil!
      target_schema, target_tree = target.not_nil!
      exports = Exports::ExportEntry.all(@bundle.exports, @settings.out_dir)
      compiler = Transforming::Compiler.new(
        @bundle,
        source_schema,
        target_schema,
        Layers::Matrix.new(@bundle.layers),
        configured,
      )
      program = compiler.compile
      program.warnings[0, 0] = @load_warnings
      @settings.check_ids(source_schema, target_schema)
      @project.timings[Project::STAGE_PARSE] = @bundle.parse_time
      @project.timings[Project::STAGE_PREPARE] = Time.instant - @started - @bundle.parse_time
      Errors.fail(files_first(@errors + @settings.errors + compiler.errors), program.warnings)

      Prepared.new(program, source_tree, target_tree, exports, @bundle.sheet_count)
    end

    private def load_tree(name : Trees::TreeName, id : String) : {Schemas::Schema, Trees::Tree}?
      inputs = Imports::TreeInputs.new(name, @bundle.inputs(name), @base, @project.libs, id)
      begin
        inputs.load(@with_tree)
      rescue error : Error
        @errors << error

        nil
      rescue failure : Errors
        @errors.concat(failure.errors)

        nil
      ensure
        @load_warnings.concat(inputs.warnings)
      end
    end

    private def files_first(errors : Array(Error)) : Array(Error)
      sheets = @bundle.sheets_read
      ranked = errors.each_with_index.to_a.sort_by! do |error, index|
        diagnostic = error.diagnostic
        sheet = sheets.index(diagnostic.file) || next({0, 0, 0, 0, index})

        {1, sheet, diagnostic.line || 0, diagnostic.column || 0, index}
      end

      ranked.map(&.[0])
    end

    private def configured : Hash(String, Syntax::CustomAttribute)
      given = Config.standing(@bundle.custom_attributes, &.itself).to_h { |custom| {custom.name, custom} }

      given.transform_values { |custom| custom.copy_with(values: read_through(custom, given, Set{custom.name})) }
    end

    private def read_through(
      custom : Syntax::CustomAttribute, given : Hash(String, Syntax::CustomAttribute), seen : Set(String),
    ) : Array(Syntax::Value)
      values = custom.values
      var = values.first if values.size == 1 && values.first.kind.call?
      return values unless var

      read = var.args.first
      none = [Syntax::Value.new(Syntax::ValueKind::Null, Syntax::Value::WORD_NONE, var.position)]
      found = given[read.text]?
      @errors << Functions::UnknownCustomAttributeError.new(read.position, read.text, given.keys) unless found
      return none if found.nil? || seen.includes?(read.text)

      read_through(found, given, seen | Set{read.text})
    end
  end
end
