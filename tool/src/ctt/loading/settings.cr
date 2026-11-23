require "../diagnostics/collecting"

module Ctt::Loading
  class Settings
    include Diagnostics::Collecting

    SETTING_SOURCE_ID = "source-id"
    SETTING_OUT_DIR   = "out-dir"
    SETTING_NAMES     = [SETTING_SOURCE_ID, SETTING_OUT_DIR]

    DEFAULT_SOURCE_ID = "id"
    DEFAULT_OUT_DIR   = ".ctt"

    getter source_id = DEFAULT_SOURCE_ID
    getter out_dir : Path

    @appliers : Hash(String, Proc(Syntax::Setting, Path, Nil))

    def initialize(settings : Array({Syntax::Setting, Path}), entry_folder : Path)
      @out_dir = entry_folder / DEFAULT_OUT_DIR
      @appliers = {
        SETTING_SOURCE_ID => ->(setting : Syntax::Setting, _folder : Path) { apply_source_id(setting) },
        SETTING_OUT_DIR   => ->(setting : Syntax::Setting, folder : Path) { apply_out_dir(setting, folder) },
      }

      settings.each { |setting, folder| checking { apply(setting, folder) } }
    end

    private def apply(setting : Syntax::Setting, folder : Path) : Nil
      applier = @appliers[setting.name]? || raise UnknownSettingError.new(setting.position, setting.name)
      check_string(setting)

      applier.call(setting, folder)
    end

    private def check_string(setting : Syntax::Setting) : Nil
      value = setting.value
      raise Transforming::UnquotedTextError.new(value.position, value.text) unless value.literal
      return unless value.number

      raise Transforming::TypeMismatchError.new(value.position, setting.name, [Domain::Schema::TYPE_STRING], "a number")
    end

    private def apply_source_id(setting : Syntax::Setting) : Nil
      @source_id = setting.value.text
    end

    private def apply_out_dir(setting : Syntax::Setting, folder : Path) : Nil
      text = setting.value.text
      @out_dir = Path[text].absolute? ? Path[text] : (folder / text).normalize
    end
  end
end
