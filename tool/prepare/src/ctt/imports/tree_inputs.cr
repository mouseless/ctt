module Ctt::Imports
  class TreeInputs
    PLACED = Trees::Value.new({} of String => Trees::Value)

    alias Loaded = {text: TreeText, content: Trees::Value, value: Trees::Value}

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
      read = [] of Loaded
      framings = [] of RefFrame::Framing
      trees.each do |input, folder|
        placement = input.placement
        next if placement && Diagnostics::Collecting.collect(errors) { check_wildcards(input, placement) }.nil?

        (Diagnostics::Collecting.collect(errors) { texts(input, folder) } || [] of JsonText).each do |text|
          content = Diagnostics::Collecting.collect(errors) { text.read } || next
          value = content
          landings = [] of Landing
          if placement
            keyless = [] of Trees::TreeIdCheck::Keyless
            value = Trees::Value.new(
              placed(placement, content, text.captures, schema.root, schema, keyless, landings),
            )
            at = text.origin || text.shown
            errors.concat(keyless.map { |key| Trees::GeneratedIdError.new(at, key.node_type, key.key).as(Error) })
            framing(placement, schema.root, value, schema, text, content).try { |framing| framings << framing }
          elsif object = content.as_h?
            framings << RefFrame::Framing.new(text, content, object, schema.root)
          end
          errors.concat(checked(text, content, value, schema, landings))
          read << {text: text, content: content, value: value}
        end
      end

      Errors.fail(errors)
      return treeless(schema) if read.empty?

      frames = ref_frames(framings, read.size, schema)
      first = read.first[:text]
      merged = read.first[:value]
      merge = Trees::Merge.new(schema)
      read[1..].each { |loaded| merge.merge(merged, loaded[:value]) }
      Errors.fail(duplicates(read, merged, schema)) if read.size > 1

      by_object = {} of UInt64 => Trees::Node if frames.any?(&.refs?)
      reader = TreeReader.new(schema, @name, by_object)
      tree = reader.tree(merged).tap(&.source=(first.shown))
      by_object.try do |objects|
        merge.each_merged { |object, into| objects[into]?.try { |node| objects[object] = node } }
        relink(tree, frames, objects)
      end
      places = RefPlaces.new(frames, framings, schema, by_object, tree, first.origin || first.shown)
      @warnings = Errors.by_place(@warnings + dangling_references(tree, places))
      Errors.fail(wrong_references(tree, places))
      Errors.fail(relation_conflicts(tree, reader, places))

      tree
    end

    private def relation_conflicts(tree : Trees::Tree, reader : TreeReader, places : RefPlaces) : Array(Error)
      binding = CrossLinks::BindRelations.new(tree.nodes) { |owner, attribute_key| reader.child(owner, attribute_key) }
      conflicts = binding.execute
      tree.reindex if binding.built?

      conflicts.map do |conflict|
        name = conflict.attribute.key.naming.kebab
        opposite = conflict.attribute.relation.not_nil!.opposite.not_nil!
        at = places.at(conflict.node, conflict.attribute, conflict.target.ref_id)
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
      return [] of RefFrame if texts == 1 && framings.none?(&.holder)

      RefFrame.all(framings, schema)
    end

    private def relink(tree : Trees::Tree, frames : Array(RefFrame), by_object : Hash(UInt64, Trees::Node)) : Nil
      by_ref_id = tree.nodes.index_by(&.ref_id)
      rewrites = frames.flat_map(&.reading(by_object, by_ref_id).rewrites(@warnings))
      return if rewrites.all? { |rewrite| rewrite[:kept] == rewrite[:ref].values }

      rewrites.each { |rewrite| RefFrame.write(rewrite) }
      tree.relink
    end

    private def dangling_references(tree : Trees::Tree, places : RefPlaces) : Array(Diagnostics::Diagnostic)
      tree.dangling_references.map do |dangling|
        at = places.at(dangling.node, dangling.attribute, dangling.ref_id)
        warning = CrossLinks::DanglingRefWarning.at(at, dangling.attribute.key.naming.kebab, dangling.ref_id)
        warning.copy_with(rank: listed_rank(tree, dangling.node, dangling.attribute))
      end
    end

    private def listed_rank(tree : Trees::Tree, node : Trees::Node, attribute : Attributes::Attribute) : Int32
      (tree.nodes.index(node) || 0) * 1000 + (node.node_type.attributes.keys.index(attribute.key) || 0) + 1
    end

    private def wrong_references(tree : Trees::Tree, places : RefPlaces) : Array(Error)
      tree.wrong_references.map do |wrong|
        at = places.at(wrong.node, wrong.attribute, wrong.target.ref_id)
        name = wrong.attribute.key.naming.kebab
        pointed = wrong.attribute.pointing.not_nil!.keyword
        rank = listed_rank(tree, wrong.node, wrong.attribute)
        CrossLinks::WrongNodeTypeError.new(at, name, pointed, wrong.target).ranked(rank).as(Error)
      end
    end

    private def framing(
      placement : Syntax::Placement,
      node_type : Schemas::NodeType,
      holder : Trees::Value,
      schema : Schemas::Schema,
      text : JsonText,
      content : Trees::Value,
    ) : RefFrame::Framing?
      placement.places.each do |place|
        attribute = node_type.attribute_named(place.name) || next
        inner = place.placement
        held = schema.held_type(attribute, inner ? PLACED : content)
        if inner
          next unless held

          return framing(inner, held, landed(place, attribute, holder), schema, text, content)
        end

        if held && (place.match || !attribute.collection.hash?)
          object = content.as_h
          return RefFrame::Framing.new(text, content, object, held, object)
        end
        next if place.match || !(schema.held?(attribute) || attribute.attribute_type.ref?)

        landed_in = holder.as_h unless node_type.same?(schema.root)
        return RefFrame::Framing.new(text, content, {attribute.key => content}, node_type, landed_in)
      end
    end

    private def landed(place : Syntax::Place, attribute : Attributes::Attribute, holder : Trees::Value) : Trees::Value
      value = holder.as_h[attribute.key]
      return value unless place.match

      value.as_a?.try(&.first) || value.as_h.first_value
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
      landings : Array(Landing),
    ) : Hash(String, Trees::Value)
      placement.places.each_with_object({} of String => Trees::Value) do |place, object|
        attribute = node_type.try(&.attribute_named(place.name))
        attribute_key = attribute.try(&.key) || place.name.naming.camel
        held = attribute.try { |found| schema.held_type(found, place.placement ? PLACED : content) }
        value = place.placement.try do |inner|
          Trees::Value.new(placed(inner, content, captures, held, schema, keyless, landings))
        end || content
        place.match.try { |match| value = keyed(value, captures[match.index - 1], attribute, held, keyless) }
        landings << Landing.new(object, attribute_key, !place.match.nil?) unless place.placement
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

      object[child.id_key] = Trees::Value.new(key)

      Trees::Value.new([value])
    end

    private def checked(
      text : TreeText,
      content : Trees::Value,
      value : Trees::Value,
      schema : Schemas::Schema,
      landings : Array(Landing),
    ) : Array(Error)
      found = Trees::TreeTypeCheck.new(schema).check(value) + identified(value, schema)

      in_file_order(found.map do |finding|
        at = text.place(content, Landing.in_file(landings, finding.place))
        {finding.at, finding.error(at).as(Error)}
      end)
    end

    private def duplicates(read : Array(Loaded), merged : Trees::Value, schema : Schemas::Schema) : Array(Error)
      found = identified(merged, schema).map do |finding|
        index = read.rindex { |loaded| loaded[:text].holds?(loaded[:content], finding.place) }
        text, content = read[index || 0][:text], read[index || 0][:content]
        at = index ? text.place(content, finding.place) : text.origin || text.shown

        {[index || 0] + finding.at, finding.error(at).as(Error)}
      end

      in_file_order(found)
    end

    private def identified(value : Trees::Value, schema : Schemas::Schema) : Array(Trees::TreeIdCheck::Finding)
      check = Trees::TreeIdCheck.new(schema)

      check.check(value).map(&.as(Trees::TreeIdCheck::Finding)) + check.keyless + check.mismatches
    end

    private def in_file_order(found : Array({Array(Int32), Error})) : Array(Error)
      found.each_with_index.to_a.sort_by { |(at, _), index| {at, index} }.map { |(_, error), _| error }
    end

    private def declared_schema : Schemas::Schema?
      schemas = @inputs.select { |input, _| input.kind.schema? }
      return nil if schemas.empty?

      errors = [] of Error
      schema = Schemas::Schema.empty(@id)
      readers = schemas.flat_map do |input, folder|
        next [WrittenSchema.new(input.block.not_nil!).as(SchemaReader)] if input.block

        Diagnostics::Collecting.collect(errors) { file_schemas(input, folder) } || [] of SchemaReader
      end
      Schemas::SchemaBlocks.new(schema, errors, @name).declare(readers)
      Errors.fail(errors)

      schema
    end

    private def file_schemas(input : Syntax::TreeInput, folder : Path) : Array(SchemaReader)
      src = input.src.not_nil!
      texts = texts(input, folder)
      raise Sheets::MissingFileError.new(src.position, src.text) if texts.empty?

      texts.map { |text| file_schema(text).as(SchemaReader) }
    end

    private def file_schema(text : JsonText) : SchemaReader
      json = text.parse
      raise Schemas::SchemaRootError.new(text.locator([] of JsonPlaces::Step).position) unless json.as_h?

      JsonSchema::BlockReader.new(json, text)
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
