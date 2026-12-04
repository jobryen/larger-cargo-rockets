local util = require("util")

local cargo_silo_entity_name = "larger-cargo-rockets-cargo-rocket-silo"
local cargo_silo_item_name = "larger-cargo-rockets-cargo-rocket-silo"
local cargo_silo_recipe_name = "larger-cargo-rockets-cargo-rocket-silo"
local cargo_tech_name = "larger-cargo-rockets-cargo-rockets"
local cargo_rocket_entity_name = "larger-cargo-rockets-cargo-silo-rocket"
local cargo_rocket_part_recipe_name = "larger-cargo-rockets-cargo-rocket-part"

local startup_settings = settings.startup

local function startup_value(name)
  return startup_settings[name] and startup_settings[name].value
end

local function clamp_min(value, minimum)
  value = value or minimum
  if value < minimum then
    return minimum
  end
  return value
end

local capacity_multiplier = clamp_min(startup_value("larger-cargo-rockets-cargo-capacity-multiplier"), 1)
local rocket_cost_multiplier = clamp_min(startup_value("larger-cargo-rockets-cargo-rocket-cost-multiplier"), 1)
local silo_build_cost_multiplier = clamp_min(startup_value("larger-cargo-rockets-cargo-silo-build-cost-multiplier"), 1)
local use_classic_cargo_rocket_sprite = startup_value("larger-cargo-rockets-use-classic-cargo-rocket-sprite") ~= false
local research_cost = clamp_min(startup_value("larger-cargo-rockets-research-cost"), 1)

local function rounded(value)
  return math.floor(value + 0.5)
end

local function copy_icons(prototype, tint)
  local icons

  if prototype.icons then
    icons = table.deepcopy(prototype.icons)
  elseif prototype.icon then
    icons = {
      {
        icon = prototype.icon,
        icon_size = prototype.icon_size or 64,
        icon_mipmaps = prototype.icon_mipmaps
      }
    }
  end

  if not icons then
    return nil
  end

  for _, icon_data in pairs(icons) do
    icon_data.tint = icon_data.tint or tint
  end

  return icons
end

local function apply_icons(prototype, icons)
  if not icons then
    return
  end

  prototype.icons = icons
  prototype.icon = nil
  prototype.icon_size = nil
  prototype.icon_mipmaps = nil
end

local function multiply_ingredient(ingredient, multiplier)
  local result = table.deepcopy(ingredient)

  if result.amount then
    result.amount = rounded(result.amount * multiplier)
  elseif result[2] then
    result[2] = rounded(result[2] * multiplier)
  end

  if result.amount_min then
    result.amount_min = rounded(result.amount_min * multiplier)
  end

  if result.amount_max then
    result.amount_max = rounded(result.amount_max * multiplier)
  end

  return result
end

local function multiply_ingredients(ingredients, multiplier)
  local result = {}

  for _, ingredient in pairs(ingredients or {}) do
    table.insert(result, multiply_ingredient(ingredient, multiplier))
  end

  return result
end

local function ingredient_name(ingredient)
  return ingredient.name or ingredient[1]
end



local function set_single_item_result(recipe, item_name)
  recipe.result = nil
  recipe.result_count = nil
  recipe.results = {
    {
      type = "item",
      name = item_name,
      amount = 1
    }
  }
  recipe.main_product = item_name
end


local function get_required_prototype(type_name, prototype_name, description)
  local prototype = data.raw[type_name] and data.raw[type_name][prototype_name]

  if not prototype then
    error("Larger Cargo Rockets could not find " .. description .. ".")
  end

  return prototype
end

local function has_recipe_productivity_effect(effects, recipe_name, change)
  for _, effect in ipairs(effects or {}) do
    if effect.type == "change-recipe-productivity" and effect.recipe == recipe_name and effect.change == change then
      return true
    end
  end

  return false
end

local function mirror_rocket_part_productivity_effects(target_recipe_name)
  for _, technology in pairs(data.raw["technology"] or {}) do
    local effects_to_add = {}

    for _, effect in ipairs(technology.effects or {}) do
      if effect.type == "change-recipe-productivity" and effect.recipe == "rocket-part" then
        local cargo_effect = table.deepcopy(effect)
        cargo_effect.recipe = target_recipe_name
        table.insert(effects_to_add, cargo_effect)
      end
    end

    for _, effect in ipairs(effects_to_add) do
      technology.effects = technology.effects or {}

      if not has_recipe_productivity_effect(technology.effects, target_recipe_name, effect.change) then
        table.insert(technology.effects, effect)
      end
    end
  end
end

local function apply_classic_cargo_rocket_graphics(rocket)
  -- Full visual block adapted from Classic Rocket Silo 0.2.0.
  -- Keep this on the private cargo rocket entity only; vanilla rockets stay unchanged.
  rocket.shadow_slave_entity = rocket.shadow_slave_entity or "rocket-silo-rocket-shadow"
  rocket.cargo_pod_entity = rocket.cargo_pod_entity or "cargo-pod"

  -- The cargo pod appears briefly above the rocket, then attaches. This offset keeps the
  -- pod/alt-mode icon aligned with the shorter classic rocket body.
  rocket.cargo_attachment_offset = util.by_pixel(0, -41)

  rocket.glow_light = {
    intensity = 1,
    size = 30,
    shift = {0, 1.5},
    color = {r = 1.0, g = 1.0, b = 1.0}
  }

  rocket.rocket_sprite = util.add_shift_offset(util.by_pixel(0, 32 * 3.5), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-02-rocket.png",
    width = 310,
    height = 596,
    shift = util.by_pixel(-5, -27),
    scale = 0.5
  })

  rocket.rocket_shadow_sprite = util.add_shift_offset(util.by_pixel(-146, -120), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-09-rocket-shadow.png",
    priority = "medium",
    width = 672,
    height = 216,
    draw_as_shadow = true,
    shift = util.by_pixel(146, 121),
    scale = 0.5
  })

  rocket.rocket_glare_overlay_sprite = util.add_shift_offset(util.by_pixel(0, 112 + 112), {
    filename = "__larger-cargo-rockets__/graphics/rocket/03-rocket-over-glare.png",
    blend_mode = "additive",
    width = 481,
    height = 481,
    shift = util.by_pixel(-2, -2),
    flags = { "linear-magnification", "linear-minification" }
  })

  rocket.rocket_smoke_top1_animation = util.add_shift_offset(util.by_pixel(0 - 66, -112 + 28 + 232 + 32), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-12-rocket-smoke.png",
    priority = "medium",
    tint = { r = 0.8, g = 0.8, b = 1, a = 0.8 },
    width = 80,
    height = 286,
    frame_count = 24,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.5 / 2 * 1.3,
    shift = util.by_pixel(-1, -3)
  })

  rocket.rocket_smoke_top2_animation = util.add_shift_offset(util.by_pixel(0 + 17, -112 + 28 + 265 + 32), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-12-rocket-smoke.png",
    priority = "medium",
    tint = { r = 0.8, g = 0.8, b = 1, a = 0.8 },
    width = 80,
    height = 286,
    frame_count = 24,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.5 / 2 * 1.3,
    shift = util.by_pixel(-1, -3)
  })

  rocket.rocket_smoke_top3_animation = util.add_shift_offset(util.by_pixel(0 + 48, -112 + 28 + 252 + 32), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-12-rocket-smoke.png",
    priority = "medium",
    tint = { r = 0.8, g = 0.8, b = 1, a = 0.8 },
    width = 80,
    height = 286,
    frame_count = 24,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.5 / 2 * 1.3,
    shift = util.by_pixel(-1, -3)
  })

  rocket.rocket_smoke_bottom1_animation = util.add_shift_offset(util.by_pixel(0 - 69, -112 + 28 + 205 + 32), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-12-rocket-smoke.png",
    priority = "medium",
    tint = { r = 0.8, g = 0.8, b = 1, a = 0.7 },
    width = 80,
    height = 286,
    frame_count = 24,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.5 / 2 * 1.3,
    shift = util.by_pixel(-1, -3)
  })

  rocket.rocket_smoke_bottom2_animation = util.add_shift_offset(util.by_pixel(0 + 62, -112 + 28 + 207 + 32), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-12-rocket-smoke.png",
    priority = "medium",
    tint = { r = 0.8, g = 0.8, b = 1, a = 0.7 },
    width = 80,
    height = 286,
    frame_count = 24,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.5 / 2 * 1.3,
    shift = util.by_pixel(-1, -3)
  })

  rocket.rocket_flame_animation = util.add_shift_offset(util.by_pixel(-1, 280 - 16), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-10-jet-flame.png",
    priority = "medium",
    blend_mode = "additive",
    width = 172,
    height = 256,
    frame_count = 8,
    line_length = 8,
    animation_speed = 0.5,
    scale = 1.13 / 2,
    shift = util.by_pixel(-1, -2)
  })

  rocket.rocket_flame_left_animation = util.add_shift_offset(util.by_pixel(-32 - 28 + 3, 280 - 68 + 1), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-10-jet-flame.png",
    priority = "medium",
    blend_mode = "additive",
    width = 172,
    height = 256,
    frame_count = 8,
    line_length = 8,
    animation_speed = 0.5,
    scale = 0.345 / 2 * 1.15,
    shift = util.by_pixel(-1, -2)
  })
  rocket.rocket_flame_left_rotation = 0.0611

  rocket.rocket_flame_right_animation = util.add_shift_offset(util.by_pixel(32 + 16, 280 - 50), {
    filename = "__larger-cargo-rockets__/graphics/rocket/hr-10-jet-flame.png",
    priority = "medium",
    blend_mode = "additive",
    width = 172,
    height = 256,
    frame_count = 8,
    line_length = 8,
    animation_speed = 0.5,
    scale = 0.368 / 2 * 1.15,
    shift = util.by_pixel(-1, -2)
  })
  rocket.rocket_flame_right_rotation = 0.952

  rocket.rocket_initial_offset = {0, 1.5}
  rocket.rocket_rise_offset = {0, -3.5}
  rocket.rocket_launch_offset = {0, -256}
  rocket.rocket_render_layer_switch_distance = 7.5
  rocket.full_render_layer_switch_distance = 9
  rocket.effects_fade_in_start_distance = 4.5
  rocket.effects_fade_in_end_distance = 7.5
  rocket.shadow_fade_out_start_ratio = 0.25
  rocket.shadow_fade_out_end_ratio = 0.75
  rocket.rocket_visible_distance_from_center = 2.75
  rocket.rocket_above_wires_slice_offset_from_center = -3
  rocket.rocket_air_object_slice_offset_from_center = -5.5
end

local vanilla_silo = get_required_prototype("rocket-silo", "rocket-silo", "the vanilla rocket silo entity")
local vanilla_silo_item = get_required_prototype("item", "rocket-silo", "the vanilla rocket silo item")
local vanilla_silo_recipe = get_required_prototype("recipe", "rocket-silo", "the vanilla rocket silo recipe")
local vanilla_rocket_part_recipe = get_required_prototype("recipe", "rocket-part", "the vanilla rocket-part recipe")

local vanilla_rocket_entity_name = vanilla_silo.rocket_entity or "rocket-silo-rocket"
local vanilla_rocket_entity = get_required_prototype("rocket-silo-rocket", vanilla_rocket_entity_name, "the vanilla rocket-silo rocket entity")

local utility_constants = data.raw["utility-constants"] and data.raw["utility-constants"].default
local vanilla_lift_weight = vanilla_silo.lift_weight

if not vanilla_lift_weight and utility_constants then
  vanilla_lift_weight = utility_constants.default_rocket_lift_weight or utility_constants.rocket_lift_weight
end

vanilla_lift_weight = vanilla_lift_weight or 1000000

local base_parts_required = vanilla_silo.rocket_parts_required or 100
local base_parts_storage_cap = vanilla_silo.rocket_parts_storage_cap or base_parts_required
local cargo_tint = { r = 0.35, g = 0.80, b = 1.00, a = 1.00 }
local cargo_icons = copy_icons(vanilla_silo_item, cargo_tint)

local cargo_rocket_part_recipe = table.deepcopy(vanilla_rocket_part_recipe)
cargo_rocket_part_recipe.name = cargo_rocket_part_recipe_name
cargo_rocket_part_recipe.localised_name = { "recipe-name." .. cargo_rocket_part_recipe_name }
cargo_rocket_part_recipe.localised_description = { "recipe-description." .. cargo_rocket_part_recipe_name }
cargo_rocket_part_recipe.enabled = false
cargo_rocket_part_recipe.hidden = true
cargo_rocket_part_recipe.hidden_in_factoriopedia = true
cargo_rocket_part_recipe.hide_from_player_crafting = true
cargo_rocket_part_recipe.hide_from_stats = false
cargo_rocket_part_recipe.allow_decomposition = false
cargo_rocket_part_recipe.factoriopedia_alternative = "rocket-part"

local cargo_rocket = table.deepcopy(vanilla_rocket_entity)
cargo_rocket.name = cargo_rocket_entity_name
cargo_rocket.localised_name = { "entity-name." .. cargo_rocket_entity_name }
cargo_rocket.factoriopedia_alternative = vanilla_rocket_entity_name

if use_classic_cargo_rocket_sprite then
  apply_classic_cargo_rocket_graphics(cargo_rocket)
end

local cargo_silo_item = table.deepcopy(vanilla_silo_item)
cargo_silo_item.name = cargo_silo_item_name
cargo_silo_item.place_result = cargo_silo_entity_name
cargo_silo_item.localised_name = { "item-name." .. cargo_silo_item_name }
cargo_silo_item.localised_description = { "item-description." .. cargo_silo_item_name }
cargo_silo_item.order = (vanilla_silo_item.order or "z") .. "-b[cargo]"
apply_icons(cargo_silo_item, cargo_icons)

local cargo_silo_recipe = table.deepcopy(vanilla_silo_recipe)
cargo_silo_recipe.name = cargo_silo_recipe_name
cargo_silo_recipe.enabled = false
cargo_silo_recipe.localised_name = { "recipe-name." .. cargo_silo_recipe_name }
cargo_silo_recipe.localised_description = { "recipe-description." .. cargo_silo_recipe_name }
cargo_silo_recipe.order = (vanilla_silo_recipe.order or cargo_silo_item.order or "z") .. "-b[cargo]"
set_single_item_result(cargo_silo_recipe, cargo_silo_item_name)
cargo_silo_recipe.ingredients = multiply_ingredients(vanilla_silo_recipe.ingredients, silo_build_cost_multiplier)
apply_icons(cargo_silo_recipe, cargo_icons)

local cargo_silo = table.deepcopy(vanilla_silo)
cargo_silo.name = cargo_silo_entity_name
cargo_silo.localised_name = { "entity-name." .. cargo_silo_entity_name }
cargo_silo.localised_description = { "entity-description." .. cargo_silo_entity_name }
cargo_silo.lift_weight = rounded(vanilla_lift_weight * capacity_multiplier)
cargo_silo.rocket_parts_required = rounded(base_parts_required * rocket_cost_multiplier)
cargo_silo.rocket_parts_storage_cap = math.max(cargo_silo.rocket_parts_required, rounded(base_parts_storage_cap * rocket_cost_multiplier))
cargo_silo.rocket_entity = cargo_rocket_entity_name
cargo_silo.fixed_recipe = cargo_rocket_part_recipe_name
cargo_silo.disabled_when_recipe_not_researched = true
cargo_silo.next_upgrade = nil
cargo_silo.placeable_by = { item = cargo_silo_item_name, count = 1 }
cargo_silo.launch_to_space_platforms = true

if cargo_silo.minable then
  cargo_silo.minable = table.deepcopy(cargo_silo.minable)
  cargo_silo.minable.result = cargo_silo_item_name
  cargo_silo.minable.results = nil
end

apply_icons(cargo_silo, cargo_icons)

data:extend({
  cargo_rocket_part_recipe,
  cargo_rocket,
  cargo_silo_item,
  cargo_silo_recipe,
  cargo_silo
})

local tech_base = data.raw["technology"]["rocket-silo"] or data.raw["technology"]["space-platform"]
local tech_icons = tech_base and copy_icons(tech_base, cargo_tint) or cargo_icons




local cargo_tech = {
  type = "technology",
  name = cargo_tech_name,
  localised_name = { "technology-name." .. cargo_tech_name },
  localised_description = { "technology-description." .. cargo_tech_name },
  effects = {
    { type = "unlock-recipe", recipe = cargo_silo_recipe_name },
    { type = "unlock-recipe", recipe = cargo_rocket_part_recipe_name }
  },
  prerequisites = {
  "rocket-silo",
  "space-platform",
  "space-science-pack",
  "utility-science-pack",
  "production-science-pack"
},
  unit = {
    count = research_cost,
    ingredients = {
    { "automation-science-pack", 1 },
    { "logistic-science-pack", 1 },
    { "chemical-science-pack", 1 },
    { "production-science-pack", 1 },
    { "utility-science-pack", 1 },
    { "space-science-pack", 1 }
  },
    time = (tech_base and tech_base.unit and tech_base.unit.time) or 60
  },
  order = ((tech_base and tech_base.order) or "z") .. "-b[cargo-rockets]"
}
apply_icons(cargo_tech, tech_icons)
data:extend({ cargo_tech })

mirror_rocket_part_productivity_effects(cargo_rocket_part_recipe_name)
