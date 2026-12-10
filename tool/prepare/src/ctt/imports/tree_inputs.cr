module Ctt::Imports
  class TreeInputs
    PLACED = Trees::Value.new({} of String => Trees::Value)

    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(
      @name : Trees::TreeName,
      @inputs : Array({Syntax::TreeInput, Path}),
      @base : Path,
      @libs : Array(Path),
      @id : String,
    )
    end

    def load(
      with_tree : Bool = true,
    ) : {Schemas::Schema, Trees::Tree}
      declared = declared_schema
      first = @inputs.find { |input, _| input.kind.tree? }
      raise MissingSchemaError.new(first[0].position, @name) if first && !declared

      schema = declared || Schemas::Schema.empty(@id)

      {schema, with_tree ? tree(schema) : Trees::Tree.empty(@name, schema)}
    end

    private def treeless(schema : Schemas::Schema) : Trees::Tree
      TreeReader.new(schema, @name).tree(Trees::Value.new({} of String => Trees::Value))
    end

    private def tree(schema : Schemas::Schema) : Trees::Tree
      trees = @inputs.select { |input, _| input.kind.tree? }
      return treeless(schema) if trees.empty?

      errors = [] of Error
      read = [] of {TreeText, Trees::Value}
      framings = [] of RefFrame::Framing
      trees.each do |input, folder|
        placement = input.placement
        next if placement && Diagnostics::Collecting.collect(errors) { check_wildcards(input, placement) }.nil?

        (Diagnostics::Collecting.collect(errors) { texts(input, folder) } || [] of JsonText).each do |text|
          value = Diagnostics::Collecting.collect(errors) { text.read } || next
          content = value.as_h?
          framed = placement ? content_type(placement, schema.root, schema, value) : schema.root
          framings << {text, content, framed, !placement.nil?} if content && framed

          if placement
            keyless = [] of Trees::TreeIdCheck::Keyless
            value = Trees::Value.new(placed(placement, value, text.captures, schema.root, schema, keyless))
            at = text.origin || text.shown
            errors.concat(keyless.map { |key| Trees::GeneratedIdError.new(at, key.node_type, key.key).as(Error) })
          end
          errors.concat(checked(text, value, schema))
          read << {text, value}
        end
      end

      Errors.fail(files_first(errors))
      return treeless(schema) if read.empty?

      frames = ref_frames(framings, read.size, schema)
      first = read.first[0].shown
      merged = read.first[1]
      read[1..].each do |text, value|
        Trees::Merge.new(schema).merge(merged, value)
        errors.concat(duplicates(text, merged, schema))
      end
      Errors.fail(errors)

      by_object = {} of UInt64 => Trees::Node if frames.any?(&.refs?)
      reader = TreeReader.new(schema, @name, by_object)
      tree = begin
        reader.tree(merged).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
      by_object.try { |objects| relink(tree, frames, objects) }
      @warnings.concat(dangling_references(tree, read.first[0]))
      Errors.fail(wrong_references(tree, read.first[0]))
      Errors.fail(relation_conflicts(tree, reader, read.first[0]))

      tree
    end

    private def relation_conflicts(tree : Trees::Tree, reader : TreeReader, text : TreeText) : Array(Error)
      at = text.origin || text.shown
      binding = CrossLinks::BindRelations.new(tree.nodes) { |owner, attribute_key| reader.child(owner, attribute_key) }
      conflicts = binding.execute
      tree.reindex

      conflicts.map do |conflict|
        name = conflict.attribute.key.naming.kebab
        opposite = conflict.attribute.relation.not_nil!.opposite.not_nil!
        error = CrossLinks::RelationConflictError.new(
          at, name, conflict.node, conflict.target, opposite, conflict.named,
        )

        error.ranked(listed_rank(tree, conflict.node, conflict.attribute)).as(Error)
      end
    end

    private def ref_frames(
      framings : Array(RefFrame::Framing),
      texts : Int32,
      schema : Schemas::Schema,
    ) : Array(RefFrame)
      return [] of RefFrame if texts == 1 && framings.none? { |_, _, _, placed| placed }

      framings.map { |text, content, node_type, placed| RefFrame.new(text, content, node_type, schema, placed) }
    end

    private def relink(tree : Trees::Tree, frames : Array(RefFrame), by_object : Hash(UInt64, Trees::Node)) : Nil
      by_ref_id = tree.nodes.index_by(&.ref_id)
      rewrites = frames.flat_map(&.rewrites(by_object, by_ref_id, @warnings))
      return if rewrites.all? { |rewrite| rewrite[:kept] == rewrite[:ref][:values] }

      rewrites.each { |rewrite| RefFrame.write(rewrite) }
      tree.relink
    end

    private def dangling_references(tree : Trees::Tree, text : TreeText) : Array(Diagnostics::Diagnostic)
      at = text.origin || text.shown
      tree.dangling_references.map do |dangling|
        warning = CrossLinks::DanglingRefWarning.at(at, dangling.attribute.key.naming.kebab, dangling.ref_id)
        warning.copy_with(rank: listed_rank(tree, dangling.node, dangling.attribute))
      end
    end

    private def listed_rank(tree : Trees::Tree, node : Trees::Node, attribute : Attributes::Attribute) : Int32
      (tree.nodes.index(node) || 0) * 1000 + (node.node_type.attributes.keys.index(attribute.key) || 0) + 1
    end

    private def files_first(errors : Array(Error)) : Array(Error)
      in_files, in_sheets = errors.partition { |error| error.diagnostic.line.nil? }

      in_files + in_sheets
    end

    private def wrong_references(tree : Trees::Tree, text : TreeText) : Array(Error)
      at = text.origin || text.shown
      tree.wrong_references.map do |wrong|
        name = wrong.attribute.key.naming.kebab
        pointed = wrong.attribute.pointed.not_nil!.naming.kebab
        rank = listed_rank(tree, wrong.node, wrong.attribute)
        CrossLinks::WrongNodeTypeError.new(at, name, pointed, wrong.target).ranked(rank).as(Error)
      end
    end

    private def content_type(
      placement : Syntax::Placement,
      node_type : Schemas::NodeType,
      schema : Schemas::Schema,
      content : Trees::Value,
    ) : Schemas::NodeType?
      placement.places.each do |place|
        next if place.match

        attribute = node_type.attribute_named(place.name) || next
        inner = place.placement
        held = schema.held_type(attribute, inner ? PLACED : content)
        next unless held

        return inner ? content_type(inner, held, schema, content) : held
      end
    end

    private def check_wildcards(input : Syntax::TreeInput, placement : Syntax::Placement) : Bool
      pattern = input.src.not_nil!.text
      count = Sheets::SheetPath.wildcards(pattern)
      placement.places.each do |place|
        place.match.try do |match|
          raise MissingWildcardError.new(match.position, match.text, pattern, count) unless 1 <= match.index <= count
        end

        place.placement.try { |inner| check_wildcards(input, inner) }
      end

      true
    end

    private def placed(
      placement : Syntax::Placement,
      content : Trees::Value,
      captures : Array(String),
      node_type : Schemas::NodeType?,
      schema : Schemas::Schema,
      keyless : Array(Trees::TreeIdCheck::Keyless),
    ) : Hash(String, Trees::Value)
      placement.places.each_with_object({} of String => Trees::Value) do |place, object|
        attribute = node_type.try(&.attribute_named(place.name))
        attribute_key = attribute.try(&.key) || place.name.naming.camel
        held = attribute.try { |found| schema.held_type(found, place.placement ? PLACED : content) }
        value = place.placement.try do |inner|
          Trees::Value.new(placed(inner, content, captures, held, schema, keyless))
        end || content
        place.match.try { |match| value = keyed(value, captures[match.index - 1], attribute, held, keyless) }
        object[attribute_key] = value
      end
    end

    private def keyed(
      value : Trees::Value,
      key : String,
      attribute : Attributes::Attribute?,
      held : Schemas::NodeType?,
      keyless : Array(Trees::TreeIdCheck::Keyless),
    ) : Trees::Value
      listed = held && attribute.try(&.collection.list?)
      return Trees::Value.new({key => value}) unless listed && (object = value.as_h?)

      child = held.not_nil!
      unless child.id_attribute_key
        keyless << Trees::TreeIdCheck::Keyless.new(child.name.naming.kebab, key)
      end

      Trees::Value.new([Trees::Value.new(object.merge({child.id_key => Trees::Value.new(key)}))])
    end

    private def checked(text : TreeText, value : Trees::Value, schema : Schemas::Schema) : Array(Error)
      at = text.origin || text.shown
      mismatched = Trees::TreeTypeCheck.new(schema).check(value).map do |mismatch|
        {mismatch.at, mismatch.error(at).as(Error)}
      end

      in_file_order(mismatched + identified(text, value, schema))
    end

    private def duplicates(text : TreeText, value : Trees::Value, schema : Schemas::Schema) : Array(Error)
      in_file_order(identified(text, value, schema))
    end

    private def identified(
      text : TreeText, value : Trees::Value, schema : Schemas::Schema,
    ) : Array({Array(Int32), Error})
      check = Trees::TreeIdCheck.new(schema)
      at = text.origin || text.shown
      duplicated = check.check(value).map do |duplicate|
        {duplicate.at, Trees::DuplicateIdError.new(at, duplicate.attribute, duplicate.id, duplicate.holder).as(Error)}
      end
      keyless = check.keyless.map { |key| {key.at, Trees::GeneratedIdError.new(at, key.node_type, key.key).as(Error)} }
      mismatched = check.mismatches.map do |entry|
        {entry.at, Trees::IdMismatchError.new(at, entry.attribute, entry.key, entry.id).as(Error)}
      end

      duplicated + keyless + mismatched
    end

    private def in_file_order(found : Array({Array(Int32), Error})) : Array(Error)
      found.each_with_index.to_a.sort_by { |(at, _), index| {at, index} }.map { |(_, error), _| error }
    end

    private def declared_schema : Schemas::Schema?
      schemas = @inputs.select { |input, _| input.kind.schema? }
      return nil if schemas.empty?

      errors = [] of Error
      schema = Schemas::Schema.empty(@id)
      declaring = Schemas::SchemaBlocks.new(schema, errors, @name)
      imported_at = schemas.rindex { |input, _| input.block.nil? }
      file = imported_at.try { |at| Diagnostics::Collecting.collect(errors) { file_schema(*schemas[at]) } }
      readers = [file].compact.map(&.as(SchemaReader))
      schemas.each_with_index do |(input, _), at|
        block = input.block || next
        readers << WrittenSchema.new(block, imported_at.try { |file_at| at < file_at } || false)
      end
      declaring.declare(readers)
      Errors.fail(errors)

      schema
    end

    private def file_schema(input : Syntax::TreeInput, folder : Path) : SchemaReader
      text = read(input, folder)
      json = text.parse
      raise Schemas::SchemaRootError.new(text.shown) unless json.as_h?

      JsonSchema::BlockReader.new(json, text.shown)
    end

    private def read(input : Syntax::TreeInput, folder : Path) : JsonText
      src = input.src.not_nil!
      texts(input, folder).first? || raise Sheets::MissingFileError.new(src.position, src.text)
    end

    private def texts(input : Syntax::TreeInput, folder : Path) : Array(JsonText)
      if json = input.json
        return [JsonText.new(json.position.file, json.text, json.position)]
      end

      src = input.src.not_nil!
      if Sheets::SheetPath.glob?(src.text)
        pattern = Sheets::SheetPath.new(src.text, folder, @libs)
        return pattern.glob.map { |file| file_text(file, pattern.captures(file)) }
      end

      path = Sheets::SheetPath.new(src.text, folder, @libs).file ||
             raise Sheets::MissingFileError.new(src.position, src.text)

      [file_text(path)]
    end

    private def file_text(
      path : Path,
      captures : Array(String) = [] of String,
    ) : JsonText
      JsonText.new(path.shown_from(@base), File.read(path).lchop('\uFEFF'), captures: captures)
    end
  end
end
