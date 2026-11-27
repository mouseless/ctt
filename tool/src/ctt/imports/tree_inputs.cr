module Ctt::Imports
  class TreeInputs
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
    ) : {Schemas::Schema?, Trees::Tree}
      schema = self.schema
      return {schema, tree(schema)} if with_tree

      first = @inputs.find { |input, _| input.kind.tree? }
      raise MissingSchemaError.new(first[0].position, @name) if first && !schema

      {schema, Trees::Tree.empty(@name)}
    end

    private def treeless(schema : Schemas::Schema?) : Trees::Tree
      return Trees::Tree.empty(@name) unless schema && @name.rooted_without_tree?

      Trees::Tree.from_json(JSON::Any.new({} of String => JSON::Any), schema, @name)
    end

    private def tree(schema : Schemas::Schema?) : Trees::Tree
      trees = @inputs.select { |input, _| input.kind.tree? }
      return treeless(schema) if trees.empty?

      schema || raise MissingSchemaError.new(trees.first[0].position, @name)
      errors = [] of Error
      read = [] of {JsonText, JSON::Any}
      trees.each do |input, folder|
        placement = input.placement
        next if placement && Diagnostics::Collecting.collect(errors) { check_wildcards(input, placement) }.nil?

        (Diagnostics::Collecting.collect(errors) { texts(input, folder) } || [] of JsonText).each do |text|
          json = Diagnostics::Collecting.collect(errors) { text.parse } || next
          if placement
            keyless = [] of Trees::TreeIdCheck::Keyless
            json = JSON::Any.new(placed(placement, json, text.captures, schema.root, schema, keyless))
            at = text.origin || text.shown
            errors.concat(keyless.map { |key| Trees::GeneratedIdError.new(at, key.node_type, key.key).as(Error) })
          end
          errors.concat(checked(text, json, schema))
          read << {text, json}
        end
      end

      Errors.fail(files_first(errors))
      return Trees::Tree.empty(@name) if read.empty?

      first = read.first[0].shown
      merged = read.first[1]
      read[1..].each do |text, json|
        merge(merged, json, schema)
        errors.concat(duplicates(text, merged, schema))
      end
      Errors.fail(errors)

      tree = begin
        Trees::Tree.from_json(merged, schema, @name).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
      Errors.fail(wrong_references(tree, read.first[0]))

      tree
    end

    private def files_first(errors : Array(Error)) : Array(Error)
      in_files, in_sheets = errors.partition { |error| error.diagnostic.line.nil? }

      in_files + in_sheets
    end

    private def wrong_references(tree : Trees::Tree, text : JsonText) : Array(Error)
      at = text.origin || text.shown
      tree.wrong_references.map do |wrong|
        name = wrong.attribute.key.naming.kebab
        pointed = wrong.attribute.node_type.not_nil!.naming.kebab
        CrossLinks::WrongNodeTypeError.new(at, name, pointed, wrong.target).as(Error)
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
      content : JSON::Any,
      captures : Array(String),
      node_type : Schemas::NodeType?,
      schema : Schemas::Schema,
      keyless : Array(Trees::TreeIdCheck::Keyless),
    ) : Hash(String, JSON::Any)
      placement.places.each_with_object({} of String => JSON::Any) do |place, json|
        attribute = node_type.try(&.attribute_named(place.name))
        attribute_key = attribute.try(&.key) || place.name.naming.camel
        held = attribute.try { |found| schema.node_type(found) if found.attribute_type.node_type? }
        value = place.placement.try do |inner|
          JSON::Any.new(placed(inner, content, captures, held, schema, keyless))
        end || content
        place.match.try { |match| value = keyed(value, captures[match.index - 1], attribute, held, keyless) }
        json[attribute_key] = value
      end
    end

    private def keyed(
      value : JSON::Any,
      key : String,
      attribute : Attributes::Attribute?,
      held : Schemas::NodeType?,
      keyless : Array(Trees::TreeIdCheck::Keyless),
    ) : JSON::Any
      listed = held && attribute.try(&.collection.list?)
      return JSON::Any.new({key => value}) unless listed && (object = value.as_h?)

      child = held.not_nil!
      unless child.id_attribute_key
        keyless << Trees::TreeIdCheck::Keyless.new(child.name.naming.kebab, key)
      end

      JSON::Any.new([JSON::Any.new(object.merge({child.id_key => JSON::Any.new(key)}))])
    end

    private def checked(text : JsonText, json : JSON::Any, schema : Schemas::Schema) : Array(Error)
      at = text.origin || text.shown
      mismatched = Trees::TreeTypeCheck.new(schema).check(json).map do |mismatch|
        error = Attributes::TypeMismatchError.new(at, mismatch.attribute, mismatch.types, mismatch.given)
        {mismatch.at, error.as(Error)}
      end

      in_file_order(mismatched + identified(text, json, schema))
    end

    private def duplicates(text : JsonText, json : JSON::Any, schema : Schemas::Schema) : Array(Error)
      in_file_order(identified(text, json, schema))
    end

    private def identified(text : JsonText, json : JSON::Any, schema : Schemas::Schema) : Array({Array(Int32), Error})
      check = Trees::TreeIdCheck.new(schema)
      at = text.origin || text.shown
      duplicated = check.check(json).map do |duplicate|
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

    private def schema : Schemas::Schema?
      schemas = @inputs.select { |input, _| input.kind.schema? }
      return nil if schemas.empty?

      errors = [] of Error
      imported_at = schemas.rindex { |input, _| input.block.nil? }
      read = imported_at.try { |at| Diagnostics::Collecting.collect(errors) { imported_schema(*schemas[at], errors) } }
      schema = read || Schemas::Schema.empty(@id)
      before_file = imported_at.try { |at| schemas[0...at].count { |input, _| input.block } } || 0
      blocks = schemas.compact_map { |input, _| input.block }
      Schemas::SchemaBlocks.new(schema, errors, @name).declare(blocks, before_file)
      Errors.fail(errors)

      schema
    end

    private def imported_schema(input : Syntax::TreeInput, folder : Path, errors : Array(Error)) : Schemas::Schema
      text = read(input, folder)
      json = text.parse

      begin
        Schemas::Schema.from_json(json, text.shown, @id, @name).tap do |schema|
          errors.concat(schema.errors)
          Trees::TreeTypeCheck.new(schema).check_defaults.each do |mismatch|
            errors << Attributes::TypeMismatchError.new(text.shown, mismatch.attribute, mismatch.types, mismatch.given)
          end
        end
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
      end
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
      JsonText.new(path.shown_from(@base), File.read(path), captures: captures)
    end

    private def merge(base : JSON::Any, patch : JSON::Any, schema : Schemas::Schema) : Nil
      merge_into(base.as_h, patch.as_h, schema.root, schema)
    end

    private def merge_into(
      base : Hash(String, JSON::Any),
      patch : Hash(String, JSON::Any),
      node_type : Schemas::NodeType,
      schema : Schemas::Schema,
    ) : Nil
      patch.each do |attribute_key, value|
        next if value.raw.nil?

        attribute = node_type.attribute(attribute_key)
        child = attribute.try { |held| schema.node_types[held.node_type.not_nil!] if child_list?(held) }
        if attribute.try(&.collection.hash?)
          base[attribute_key] = merge_hashes(base[attribute_key]?, value, child, schema)
        elsif child
          merged = merge_nodes(list_items(base[attribute_key]?), list_items(value), child, schema)
          base[attribute_key] = JSON::Any.new(merged)
        else
          base[attribute_key] = value
        end
      end
    end

    private def child_list?(attribute : Attributes::Attribute) : Bool
      attribute.attribute_type.node_type? && !attribute.collection.single?
    end

    private def merge_nodes(
      base : Array(JSON::Any),
      patch : Array(JSON::Any),
      node_type : Schemas::NodeType,
      schema : Schemas::Schema,
    ) : Array(JSON::Any)
      patch.each do |item|
        own = item_id(item, node_type)
        if own && (same = base.find { |existing| item_id(existing, node_type) == own })
          merge_into(same.as_h, item.as_h, node_type, schema)
        else
          base << item
        end
      end

      base
    end

    private def merge_hashes(
      base : JSON::Any?,
      patch : JSON::Any,
      node_type : Schemas::NodeType?,
      schema : Schemas::Schema,
    ) : JSON::Any
      if node_type && !node_type.id_attribute_key
        return JSON::Any.new(hash_items(base) + hash_items(patch))
      end

      merged = base.try(&.as_h?).try(&.dup) || {} of String => JSON::Any
      patch.as_h?.try &.each do |key, entry|
        held = merged[key]?.try(&.as_h?)
        incoming = entry.as_h?
        if node_type && held && incoming
          merge_into(held, incoming, node_type, schema)
        else
          merged[key] = entry
        end
      end

      JSON::Any.new(merged)
    end

    private def hash_items(value : JSON::Any?) : Array(JSON::Any)
      value.try { |held| held.as_a? || held.as_h?.try(&.values) } || [] of JSON::Any
    end

    private def list_items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    private def item_id(item : JSON::Any, node_type : Schemas::NodeType) : String?
      item.as_h?.try { |object| node_type.given_id(object) }
    end
  end
end
