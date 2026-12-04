require "../src/ctt_wording"

CALLS       = 200_000
NAMES       =  10_000
LONG_WORDS  =  20_000
STOP_WORDS  =   1_000
SHAPE_NAMES = %w(ConfigureSwaggerUIOptions GetHTMLPage2 order_line-item SalesPerson OrderCategory ÄgyptenData)

def measure(label : String, & : -> _) : Nil
  started = Time.instant
  yield
  printf "%-52s %10.2f ms\n", label, (Time.instant - started).total_milliseconds
end

def names(count : Int32) : Array(String)
  Array.new(count) { |at| "#{SHAPE_NAMES[at % SHAPE_NAMES.size]}#{at}Item" }
end

def each_call(inputs : Array(String), & : String -> _) : Nil
  CALLS.times { |at| yield inputs[at % inputs.size] }
end

{ {"repeated names", names(SHAPE_NAMES.size)}, {"distinct names", names(NAMES)} }.each do |shape, inputs|
  puts "#{CALLS} calls, #{shape}"
  measure("article") { each_call(inputs) { |text| text.wording.article } }
  measure("counted") { each_call(inputs) { |text| text.wording.counted(2) } }
  measure("inflected") { each_call(inputs) { |text| text.wording.inflected(2) } }
  measure("listed") { each_call(inputs) { |text| Ctt::Wording.listed([text, text, text]) } }
  measure("lower") { each_call(inputs) { |text| text.wording.lower } }
  measure("replace") { each_call(inputs) { |text| text.wording.replace("Item", "Line") } }
  measure("replace_all") { each_call(inputs) { |text| text.wording.replace_all("e", "E") } }
  measure("split") { each_call(inputs) { |text| text.wording.split("e") } }
  measure("upper") { each_call(inputs) { |text| text.wording.upper } }
  measure("words") { each_call(inputs) { |text| text.wording.words } }
  measure("kebab") { each_call(inputs) { |text| text.wording.kebab } }
  measure("snake") { each_call(inputs) { |text| text.wording.snake } }
  measure("constant") { each_call(inputs) { |text| text.wording.constant } }
  measure("camel") { each_call(inputs) { |text| text.wording.camel } }
  measure("pascal") { each_call(inputs) { |text| text.wording.pascal } }
  measure("title") { each_call(inputs) { |text| text.wording.title } }
  measure("sentence") { each_call(inputs) { |text| text.wording.sentence } }
  measure("plural") { each_call(inputs) { |text| text.wording.plural } }
  measure("singular") { each_call(inputs) { |text| text.wording.singular } }
  measure("without_words") { each_call(inputs) { |text| text.wording.without_words(["Item"]) } }
end

{ {"ASCII", "OrderLine"}, {"non-ASCII", "ÄgyptenData"} }.each do |shape, word|
  text = word * LONG_WORDS
  stops = Array.new(STOP_WORDS) { |at| "Stop#{at}" } << "Line" << "Data"
  puts "one #{shape} text of #{LONG_WORDS * 2} words"
  measure("words") { text.wording.words }
  measure("kebab") { text.wording.kebab }
  measure("title") { text.wording.title }
  measure("plural") { text.wording.plural }
  measure("without_words, #{stops.size} words") { text.wording.without_words(stops) }
end
