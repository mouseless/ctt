module Bake
  class Project
    ENTRY = "main.bake"

    getter entry : String
    getter emit : Set(String)

    def initialize(@entry : String, @emit : Set(String) = Set(String).new)
    end

    def run(relative_to : String = Dir.current) : Run
      bundle = Bundle.load(entry, relative_to)
      settings = Settings.new(bundle.settings, Path[entry].expand.parent)

      Bake.run(bundle, model(settings, Path[relative_to].expand), settings.emit | emit, settings.output)
    end

    private def model(settings : Settings, base : Path) : Model
      return Model.read(settings.model, settings.model.relative_to(base).to_posix.to_s) if File.exists?(settings.model)
      settings.model_value.try { |value| raise SheetError.new(value.position, "no model '#{value.text}'") }

      Model.new([] of Member)
    end
  end
end
