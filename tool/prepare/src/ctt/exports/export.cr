module Ctt::Exports
  FILE    = "file"
  OPTIONS = [FILE]

  abstract struct Export
    getter tree : Trees::TreeName

    def initialize(@tree : Trees::TreeName)
    end
  end

  struct PathExport < Export
    getter path : Syntax::SettingValue

    def initialize(tree : Trees::TreeName, @path : Syntax::SettingValue)
      super(tree)
    end
  end

  struct RulesExport < Export
    getter rules : Array(ExportRule)

    def initialize(tree : Trees::TreeName, @rules : Array(ExportRule))
      super(tree)
    end
  end

  struct SchemaExport < Export
    getter path : Syntax::SettingValue

    def initialize(tree : Trees::TreeName, @path : Syntax::SettingValue)
      super(tree)
    end
  end

  record ExportRule, rule : Syntax::Rule, file : Declarations::Value
end
