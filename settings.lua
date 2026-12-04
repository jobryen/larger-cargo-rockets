data:extend({
  {
    type = "double-setting",
    name = "larger-cargo-rockets-cargo-capacity-multiplier",
    setting_type = "startup",
    default_value = 3,
    minimum_value = 1,
    maximum_value = 100,
    order = "a"
  },
  {
    type = "int-setting",
    name = "larger-cargo-rockets-cargo-rocket-cost-multiplier",
    setting_type = "startup",
    default_value = 4,
    minimum_value = 1,
    maximum_value = 100,
    order = "b"
  },
  {
    type = "double-setting",
    name = "larger-cargo-rockets-cargo-silo-build-cost-multiplier",
    setting_type = "startup",
    default_value = 1,
    minimum_value = 1,
    maximum_value = 100,
    order = "c"
  },
  {
    type = "bool-setting",
    name = "larger-cargo-rockets-use-classic-cargo-rocket-sprite",
    setting_type = "startup",
    default_value = true,
    order = "d"
  },
  {
    type = "int-setting",
    name = "larger-cargo-rockets-research-cost",
    setting_type = "startup",
    default_value = 1000,
    minimum_value = 1,
    maximum_value = 100000,
    order = "e"
  }
})
