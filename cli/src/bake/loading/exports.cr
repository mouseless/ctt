require "../diagnostics/collecting"

module Bake::Loading
  # What the entry sheet exports, and where: the last path per export wins,
  # relative to the entry sheet.
  class Exports
    include Diagnostics::Collecting

    getter paths = {} of String => Path

    def initialize(settings : Array(Syntax::Setting), folder : Path)
      settings.each do |setting|
        checking do
          raise UnknownExportError.new(setting.position, setting.name) unless Baking::Result::EXPORTS.includes?(setting.name)
          raise Diagnostics::NotSupportedError.new(setting.position, setting.name) unless setting.name == Baking::Result::MODEL

          @paths[setting.name] = folder / setting.values.first.text
        end
      end
    end
  end
end
