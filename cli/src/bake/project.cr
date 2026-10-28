module Bake
  class Project
    ENTRY = "main.bake"

    getter entry : String
    getter emit : Set(String)

    def initialize(@entry : String, @emit : Set(String) = Set(String).new)
    end

    def run(relative_to : String = Dir.current) : Baking::Run
      bundle = Loading::Bundle.load(entry, relative_to)
      settings = Loading::Settings.new(bundle.settings, Path[entry].expand.parent)

      Bake.run(bundle, model(settings, Path[relative_to].expand), settings, emit)
    end

    private def model(settings : Loading::Settings, base : Path) : Domain::Model
      return Domain::Model.read(settings.model, settings.model.relative_to(base).to_posix.to_s) if File.exists?(settings.model)
      settings.model_value.try { |value| raise Diagnostics::SheetError.new(value.position, "no model '#{value.text}'") }

      Domain::Model.new([] of Domain::Member)
    end
  end
end
