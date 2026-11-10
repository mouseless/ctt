require "../spec_helper"

describe "bake search paths" do
  pending "imports a bare path from a --lib folder" do # TEMP: until its case migrates
    cwd = project_with(%(import "acme/theme";\nannotations {\n  type { add: entity; }\n}\n))
    search = scratch_dir
    Dir.mkdir_p(search / "acme")
    File.write(search / "acme" / "theme.bake", "define annotation {\n  entity { target: type; }\n}\n")
    File.write(search / "acme" / "source.schema.json", File.read(CLI_FIXTURES / "source.schema.json"))
    sheet = %(define metamodel { src: "acme/source.schema.json"; }\n)
    File.write(cwd / "main.bake", sheet + File.read(cwd / "main.bake"))

    actual = cli(["--lib", search.to_s], cwd)

    actual.code.should eq(0)
  end

  pending "searches BAKE_LIB after --lib" do # TEMP: until its case migrates
    cwd = project_with(%(import "acme/theme";\n))
    first, second = scratch_dir, scratch_dir
    Dir.mkdir_p(second / "acme")
    File.write(second / "acme" / "theme.bake", "unknown-block\n")
    ENV["BAKE_LIB"] = [first, second].join(Process::PATH_DELIMITER)

    actual = cli([] of String, cwd)

    actual.errors.should start_with("#{Path[second / "acme" / "theme.bake"].relative_to(cwd)}:1:1: error:")
  ensure
    ENV.delete("BAKE_LIB")
  end

  pending "reads an absolute src path as is" do # TEMP: until its case migrates
    schema = (CLI_FIXTURES / "source.schema.json").expand
    cwd = project_with(%(define metamodel { src: "#{schema}"; }\nannotations {\n  type { }\n}\n))

    actual = cli([] of String, cwd)

    actual.code.should eq(0)
  end

  pending "hints where to add a search path when a bare import finds nothing" do # TEMP: until its case migrates
    cwd = project_with(%(import "acme/theme";\n))

    actual = cli([] of String, cwd)

    actual.errors.should eq(
      "main.bake:1:8: error: no sheet 'acme/theme' in the search paths\n" \
      "hint: add a search path with --lib or BAKE_LIB\n",
    )
  end
end
