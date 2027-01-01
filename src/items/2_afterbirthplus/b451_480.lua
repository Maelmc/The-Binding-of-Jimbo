-- Compound Fracture
-- Polydactyly
-- Dad's Lost Coin
SMODS.Joker {
  key = "dad_lost_coin",
  pos = { x = 4, y = 30 },
  config = {extra = {money = 4}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.money}}
  end,
  rarity = 1,
  cost = 4,
  atlas = "jokers",
  perishable_compat = false,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.discard then
      if SMODS.has_no_rank(context.other_card) then return end
      local id = context.other_card:get_id()

      local after = false
      for _, v in ipairs(context.full_hand) do
        if after then -- only the last card of the rank should give the money, so we check if there are more cards of the rank that are being discarded
          if v:get_id() == id then return end
        else
          if v == context.other_card then after = true end
        end
      end

      for _, v in pairs(G.hand.cards) do
        if (not TBOJ.table_contains(context.full_hand, v)) and v:get_id() == id then return end
      end

      for _, v in pairs(G.deck.cards) do
        if v:get_id() == id then return end
      end

      return {
        dollars = card.ability.extra.money
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"economy", "rank", "discards"}
}

-- Midnight Snack
-- Cone Head
-- Belly Button
-- Sinus Infection
-- Glaucoma
-- Parasitoid
SMODS.Joker {
  key = "parasitoid",
  pos = { x = 10, y = 30 },
  config = {extra = {num = 1, den = 3}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue + 1] = G.P_CENTERS.spiderfly_tboj_pretty_fly
    info_queue[#info_queue + 1] = G.P_CENTERS.spiderfly_tboj_blue_spider
    local num, den = SMODS.get_probability_vars(card, card.ability.extra.num, card.ability.extra.den, "tboj_parasitoid")
    return {vars = {num, den}}
  end,
  rarity = 2,
  cost = 7,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      local triggered_fly = false
      local fly_card = nil
      local triggered_spider = false
      local spider_card = nil
      if SMODS.pseudorandom_probability(card, "tboj_parasitoid", card.ability.extra.num, card.ability.extra.den, "tboj_parasitoid") then
        triggered_fly = true
        fly_card = SMODS.create_card {
          set = "tboj_spiderfly",
          key = "spiderfly_tboj_pretty_fly",
          area = G.tboj_flies
        }
        fly_card.states.visible = nil
        fly_card:add_to_deck()
        G.tboj_flies:emplace(fly_card)
      end

      if SMODS.pseudorandom_probability(card, "tboj_parasitoid", card.ability.extra.num, card.ability.extra.den, "tboj_parasitoid") then
        triggered_spider = true
        spider_card = SMODS.create_card {
            set = "tboj_spiderfly",
            key = "spiderfly_tboj_blue_spider",
            area = G.tboj_spiders
          }
        spider_card.states.visible = nil
        spider_card:add_to_deck()
        G.tboj_spiders:emplace(spider_card)
      end

      if triggered_fly or triggered_spider then
        return {
          func = function()
            if triggered_fly then
              SMODS.calculate_effect({message = localize('tboj_flies_ex')}, context.other_card)
              G.E_MANAGER:add_event(Event({
                func = function()
                  fly_card:start_materialize()
                  return true
                end
              }))
            end

            if triggered_spider then
              SMODS.calculate_effect({message = localize('tboj_spiders_ex')}, context.other_card)
              G.E_MANAGER:add_event(Event({
                func = function()
                  spider_card:start_materialize()
                  return true
                end
              }))
            end
          end
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_fly", "tboj_spider", "generation"}
}

-- Eye of Belial
-- Sulfuric Acid

-- Shade
-- Depression
-- Hushy
SMODS.Joker {
  key = "hushy",
  pos = { x = 4, y = 31 },
  config = {extra = {chips = 0, chip_mod = 8}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.chip_mod, card.ability.extra.chips}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      if context.other_card:is_suit("Clubs") then
        return {
          chips = card.ability.extra.chips
        }
      elseif not context.blueprint then
        SMODS.scale_card(card, {
          ref_value = 'chips',
          scalar_value = 'chip_mod',
        })
        return nil, true
      end
    end

    if context.end_of_round and card.ability.extra.chips ~= 0 and not context.blueprint then
      card.ability.extra.chips = 0
      return {
        message = localize('k_reset'),
        colour = G.C.RED
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "chips", "clubs", "scaling", "reset", "suit"}
}

-- Lil Monstro
SMODS.Joker {
  key = "lil_monstro",
  pos = { x = 5, y = 31 },
  config = {extra = {mult = 0, mult_mod = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult_mod, card.ability.extra.mult}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = false,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.before and not context.blueprint then
      local _count = #context.full_hand - 4
      if _count > 0 then
        SMODS.scale_card(card, {
          ref_value = 'mult',
          scalar_value = 'mult_mod',
          operation = function(ref_table, ref_value, initial, change)
            ref_table[ref_value] = initial + _count*change
          end,
        })
        return nil, true
      end
    end

    if context.joker_main then
      return {
        mult = card.ability.extra.mult
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "scaling"}
}

-- King Baby
-- Big Chubby

-- Plan C
-- D1
TBOJ.Active {
  key = "d1",
  pos = { x = 10, y = 31 },
  cost = 5,
  config = {extra = {max_charge = 1, curr_charge = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and #G.consumeables.cards > 0 and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit
  end,
  use = function(self, card, area, copier)
    local _target = pseudorandom_element(G.consumeables.cards, "tboj_d1")
    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
    G.E_MANAGER:add_event(Event({
      trigger = 'after',
      delay = 0.4,
      func = function()
        G.GAME.consumeable_buffer = 0
        play_sound('timpani')
        SMODS.add_card({ set = _target.config.center.set, key_append = "tboj_d1" })
        SMODS.calculate_effect({message = localize('tboj_plus_consumable')}, card)
        return true
      end
    }))
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"generation", "consumable", "tboj_dice"}
}

-- Void
TBOJ.Active {
  key = "void",
  pos = { x = 11, y = 31 },
  cost = 7,
  config = {extra = {max_charge = 3, curr_charge = 3}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.STATE == G.STATES.SHOP and G.shop_jokers and #G.shop_jokers.cards > 0
  end,
  use = function(self, card, area, copier)
    local to_up = #G.shop_jokers.cards
    for i = 1, #G.shop_jokers.cards do
      local target = G.shop_jokers.cards[i]
      SMODS.destroy_cards(target, {bypass_eternal = true})
      if target.ability.set == "Joker" then
        G.GAME.banned_keys[target.config.center.key] = true
        SMODS.calculate_effect({message = localize("tboj_voided")}, card)
      end
    end

    for _ = 1, to_up do
      local _poker_hands = {}
      for k, _ in pairs(G.GAME.hands) do
        if SMODS.is_poker_hand_visible(k) then
          _poker_hands[#_poker_hands+1] = k
        end
      end
      local hand = pseudorandom_element(_poker_hands, "tboj_void")
      SMODS.smart_level_up_hand(card, hand, false, 1)
    end
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_angel", "tboj_devil", "hand_type", "destroy_card"}
}

-- Pause
-- Smelter
-- Is a Spectral now
--[[TBOJ.Active {
  key = "smelter",
  pos = { x = 13, y = 31 },
  cost = 10,
  config = {extra = {max_charge = 6, curr_charge = 6}},
  loc_vars = function(self, info_queue, card)
    if not card.edition or (card.edition and not card.edition.negative) then
      info_queue[#info_queue+1] = G.P_CENTERS.e_negative
    end
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.tboj_Trinkets and #G.tboj_Trinkets.highlighted == 1
  end,
  use = function(self, card, area, copier)
    local target = G.tboj_Trinkets.highlighted[1]
    target:set_edition("e_negative",true)
    card:juice_up(0.3, 0.5)
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"editions"},
}]]

-- Compost