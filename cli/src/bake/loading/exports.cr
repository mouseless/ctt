module Bake::Loading
  # What the entry sheet exports, and where: the last path per export wins,
  # relative to the entry sheet.
  class Exports
    getter paths = {} of String => Path

    def initialize(settings : Array(Syntax::Setting), folder : Path)
      settings.each do |setting|
        unless Baking::Result::EXPORTS.includes?(setting.name)
          raise Diagnostics::SheetError.new(setting.position, "unknown export '#{setting.name}'#{Diagnostics::Hint.for(setting.name, Baking::Result::EXPORTS)}")
        end

        @paths[setting.name] = folder / setting.values.first.text
      end
    end
  end
end
