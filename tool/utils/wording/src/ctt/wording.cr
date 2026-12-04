struct Ctt::Wording
  SEPARATORS = {'-', '_', ' '}

  macro memoized(definition)
    {% method = definition.is_a?(VisibilityModifier) ? definition.exp : definition %}
    {% visibility = definition.is_a?(VisibilityModifier) ? definition.visibility : :public %}
    {% cache = "@@#{method.name.id}_memo".id %}
    {% computed = "#{method.name.id}_computed".id %}
    {% names = method.args.map(&.name) %}
    {% kept = method.args.map { |arg| arg.restriction.stringify.starts_with?("Array") ? "#{arg.name}.dup".id : arg.name } %}
    {% if names.empty? %}
      {% key = "@text".id %}
      {% kept_key = key %}
      {% key_type = String %}
    {% else %}
      {% key = "{@text, #{names.splat}}".id %}
      {% kept_key = "{@text, #{kept.splat}}".id %}
      {% key_type = "Tuple(String, #{method.args.map(&.restriction).splat})".id %}
    {% end %}

    {{cache}} = {} of {{key_type}} => {{method.return_type}}

    {% if visibility != :public %}{{visibility.id}} {% end %}def {{method.name}}{% unless names.empty? %}({{method.args.splat}}){% end %} : {{method.return_type}}
      result = {{cache}}[{{key}}]? || ({{cache}}[{{kept_key}}] = {{computed}}{% unless names.empty? %}({{names.splat}}){% end %})
      {% if visibility == :public && method.return_type.stringify.starts_with?("Array") %}result.dup{% else %}result{% end %}
    end

    private def {{computed}}{% unless names.empty? %}({{method.args.splat}}){% end %} : {{method.return_type}}
      {{method.body}}
    end
  end

  def initialize(@text : String)
  end
end
