require "../diagnostics/collecting"
require "./standing"

module Ctt::Config
  class Settings
    include Diagnostics::Collecting

    SETTING_SOURCE_ID = "source-id"
    SETTING_TARGET_ID = "target-id"
    SETTING_OUT_DIR   = "out-dir"
    SETTING_NAMES     = [SETTING_SOURCE_ID, SETTING_TARGET_ID, SETTING_OUT_DIR]

    DEFAULT_SOURCE_ID = "id"
    DEFAULT_TARGET_ID = "id"
    DEFAULT_OUT_DIR   = ".ctt"

    @appliers : Hash(String, Proc(Syntax::Setting, Path, Nil))
    @source_setting : Syntax::Setting? = nil
    @target_setting : Syntax::Setting? = nil

    getter source_id = DEFAULT_SOURCE_ID
    getter target_id = DEFAULT_TARGET_ID
    getter out_dir : Path

    def initialize(settings : Array({Syntax::Setting, Path}), entry_folder : Path)
      @out_dir = entry_folder / DEFAULT_OUT_DIR
      @appliers = {
        SETTING_SOURCE_ID => ->(setting : Syntax::Setting, _folder : Path) { apply_source_id(setting) },
        SETTING_TARGET_ID => ->(setting : Syntax::Setting, _folder : Path) { apply_target_id(setting) },
        SETTING_OUT_DIR   => ->(setting : Syntax::Setting, folder : Path) { apply_out_dir(setting, folder) },
      }

      standing = Config.standing(settings, &.[0])
      settings.each do |setting, folder|
        checking { standing.includes?({setting, folder}) ? apply(setting, folder) : applier(setting) }
      end
    end

    def check_ids(source : Schemas::Schema, target : Schemas::Schema) : Nil
      check_id(@source_setting, source, Trees::TreeName::Source.new, DEFAULT_SOURCE_ID)
      check_id(@target_setting, target, Trees::TreeName::Target.new, DEFAULT_TARGET_ID)
    end

    private def check_id(
      setting : Syntax::Setting?,
      schema : Schemas::Schema,
      tree : Trees::TreeName,
      default : String,
    ) : Nil
      value = setting.try(&.value) || return
      name = value.text
      return if name == default || schema.node_types_and_root.any?(&.attribute_key(name))

      checking { raise Selectors::AnyNodeTypeAttributeError.new(value.position, name, schema.attribute_names, tree) }
    end

    private def apply(setting : Syntax::Setting, folder : Path) : Nil
      applier(setting).call(setting, folder)
    end

    private def applier(setting : Syntax::Setting) : Proc(Syntax::Setting, Path, Nil)
      applier = @appliers[setting.name]? || raise UnknownSettingError.new(setting.position, setting.name)
      check_string(setting)

      applier
    end

    private def check_string(setting : Syntax::Setting) : Nil
      value = setting.value
      raise Declarations::UnquotedTextError.new(value.position, value.text) unless value.literal
      given = value.given || return

      raise Attributes::TypeMismatchError.new(value.position, setting.name, [Schemas::Schema::TYPE_STRING], given)
    end

    private def apply_source_id(setting : Syntax::Setting) : Nil
      @source_id = setting.value.text
      @source_setting = setting
    end

    private def apply_target_id(setting : Syntax::Setting) : Nil
      @target_id = setting.value.text
      @target_setting = setting
    end

    private def apply_out_dir(setting : Syntax::Setting, folder : Path) : Nil
      text = setting.value.text
      @out_dir = Path[text].absolute? ? Path[text] : (folder / text).normalize
    end
  end
end
