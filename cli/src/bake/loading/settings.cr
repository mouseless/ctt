require "../diagnostics/collecting"

module Bake::Loading
  # A run's settings: config blocks in import order, the last one winning.
  class Settings
    include Diagnostics::Collecting

    ORDER     = "order"
    SOURCE_ID = "source-id"
    OUT_DIR   = "out-dir"
    NAMES     = [ORDER, SOURCE_ID, OUT_DIR]

    # The attribute holding a source node's ID, unless `source-id` names
    # another.
    DEFAULT_SOURCE_ID = "id"
    # Where exports go, next to the entry sheet, unless `out-dir` names
    # another folder.
    DEFAULT_OUT_DIR = ".baked"

    getter orders = {} of String => Syntax::OrderSpec
    getter source_id = DEFAULT_SOURCE_ID
    # Where exports go, relative to the sheet setting it.
    getter out_dir : Path

    # Each setting, by name, with what applies it, given its sheet's folder.
    @appliers : Hash(String, Proc(Syntax::Setting, Path, Nil))

    # `entry_folder` holds the entry sheet, beside which exports go by
    # default.
    def initialize(settings : Array({Syntax::Setting, Path}), entry_folder : Path)
      @out_dir = entry_folder / DEFAULT_OUT_DIR
      @appliers = {
        ORDER     => ->(setting : Syntax::Setting, _folder : Path) { apply_orders(setting) },
        SOURCE_ID => ->(setting : Syntax::Setting, _folder : Path) { apply_source_id(setting) },
        OUT_DIR   => ->(setting : Syntax::Setting, folder : Path) { apply_out_dir(setting, folder) },
      }
      settings.each { |setting, folder| checking { apply(setting, folder) } }
    end

    private def apply(setting : Syntax::Setting, folder : Path) : Nil
      applier = @appliers[setting.name]? || raise UnknownSettingError.new(setting.position, setting.name)

      applier.call(setting, folder)
    end

    # `order { source: main base; }`: an order per target.
    private def apply_orders(setting : Syntax::Setting) : Nil
      setting.settings.each { |target| checking { apply_order(target) } }
    end

    # `source-id: "name";`
    private def apply_source_id(setting : Syntax::Setting) : Nil
      @source_id = setting.values.first.text
    end

    # `out-dir: "./out";`, from the sheet setting it.
    private def apply_out_dir(setting : Syntax::Setting, folder : Path) : Nil
      text = setting.values.first.text
      @out_dir = Path[text].absolute? ? Path[text] : (folder / text).normalize
    end

    private def apply_order(target : Syntax::Setting) : Nil
      unless Baking::Result::TARGETS.includes?(target.name)
        raise UnknownTargetError.new(target.position, target.name)
      end

      value = target.values.first
      Parsing::OrderParser.spec(value.text, value.position).try { |spec| @orders[target.name] = spec }
    end
  end
end
