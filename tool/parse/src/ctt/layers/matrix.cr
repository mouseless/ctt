module Ctt::Layers
  class Matrix
    AXIS_TIER  = "tier"
    AXIS_LEVEL = "level"

    OFFSETS        = -5000_i64..5000_i64
    OFFSETS_GLOBAL = Int32::MIN.to_i64..Int32::MAX.to_i64

    ANCHOR_OFFSETS = {
      "absolutemin" => OFFSETS.begin,
      "min"         => OFFSETS.begin + 10,
      "max"         => OFFSETS.end - 10,
      "absolutemax" => OFFSETS.end,
    }
    ANCHOR_OFFSETS_GLOBAL = {
      "absolutemin" => OFFSETS_GLOBAL.begin,
      "min"         => OFFSETS_GLOBAL.begin + 10,
      "max"         => OFFSETS_GLOBAL.end - 10,
      "absolutemax" => OFFSETS_GLOBAL.end,
    }
  end
end
