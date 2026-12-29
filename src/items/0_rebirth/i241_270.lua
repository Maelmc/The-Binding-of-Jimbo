-- Contract From Below
SMODS.Joker {
  key = "contract_from_below",
  pos = {x = 0, y = 16},
  config = {extra = {num = 1, den = 3}},
  loc_vars = function(self, info_queue, card)
    local num, den = SMODS.get_probability_vars(card, card.ability.extra.num, card.ability.extra.den, "tboj_contract_from_below")
    return {vars = {num, den}}
  end,
  rarity = 1,
  cost = 4,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
  end,
  calc_dollar_bonus = function(self, card)
    local _m = G.GAME.blind.dollars * 2
    if SMODS.pseudorandom_probability(card, "tboj_contract_from_below", card.ability.extra.num, card.ability.extra.den, "tboj_contract_from_below") then
      _m = -G.GAME.blind.dollars
    end
    return _m
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "chance", "economy", "lose_economy"}
}

-- Infamy
-- Trinity Shield
-- Tech .5
-- 20/20
SMODS.Joker {
  key = "20_20",
  pos = {x = 4, y = 16},
  config = {extra = {repetitions = 1, times = 0, Xmult_neg = 0.9}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.repetitions, card.ability.extra.Xmult_neg}}
  end,
  rarity = 3,
  cost = 8,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.repetition and (context.cardarea == G.play or context.cardarea == "unscored") then
      card.ability.extra.times = card.ability.extra.times + 1
      return {
        repetitions = card.ability.extra.repetitions
      }
    end

    if context.joker_main and card.ability.extra.times > 0 then
      return {
        Xmult = card.ability.extra.Xmult_neg ^ card.ability.extra.times
      }
    end

    if context.after then
      card.ability.extra.times = 0
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"retrigger", "xmult"}
}

-- Blue Map
-- BFFS!
-- Hive Mind
SMODS.Joker {
  key = "hive_mind",
  pos = {x = 7, y = 16},
  config = {extra = {repetitions = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.repetitions}}
  end,
  rarity = 2,
  cost = 7,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.retrigger_joker_check and context.other_card.ability and context.other_card.ability.set == "tboj_spiderfly" then
      return {
        repetitions = card.ability.extra.repetitions
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"retrigger", "tboj_fly", "tboj_spider"}
}

-- There's Options
-- BOGO Bombs
-- Starter Deck
-- Little Baggy
-- Magic Scab
-- Blood Clot
-- Screw
-- Hot Bombs
-- Fire Mind
-- Missing No.
SMODS.Joker {
  key = "missing_no",
  pos = {x = 2, y = 17},
  config = {extra = {mult_mod = 2, mult = 0}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = {set = 'Other', key = 'tboj_reroll'}
    return {vars = {card.ability.extra.mult_mod, card.ability.extra.mult}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = false,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
      for k, v in ipairs(G.jokers.cards) do
        if (v.config.center.key ~= "j_tboj_missing_no") and TBOJ.can_reroll(v) then
          local _k = SMODS.poll_object({type = v.ability.set, seed = "tboj_missing_no" .. G.GAME.round_resets.ante})
          TBOJ.reroll(v, _k)
        end
      end
    end

    if context.joker_main then
      return {
        mult = card.ability.extra.mult
      }
    end

    if context.tboj_reroll and not context.blueprint then
      SMODS.scale_card(card, {
        ref_value = 'mult',
        scalar_value = 'mult_mod',
        message_colour = G.C.MULT
      })
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"joker"}
}

-- Dark Matter
-- Black Candle
SMODS.Joker {
  key = "black_candle",
  pos = {x = 4, y = 17},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    return {vars = {}}
  end,
  rarity = 3,
  cost = 8,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  in_pool = function (self, args)
    return
    (
      (next(SMODS.find_card("j_tboj_black_candle", true))) -- so that it can still appear with showman
      or (G.GAME.modifiers.enable_eternals_in_shop or G.GAME.modifiers.enable_perishables_in_shop or G.GAME.modifiers.enable_rentals_in_shop)
    )
    and TBOJ.in_pool(self, args)
  end,
  add_to_deck = function (self, card, from_debuff)
    if not from_debuff then
      local bc = SMODS.find_card("j_tboj_black_candle", true)
      if not bc[1] then -- if it's the first black candle, save the current state
        card.ability.extra.original_eternal = G.GAME.modifiers.enable_eternals_in_shop
        card.ability.extra.original_perishable = G.GAME.modifiers.enable_perishables_in_shop
        card.ability.extra.original_rental = G.GAME.modifiers.enable_rentals_in_shop

      else -- otherwise, copy from other black candles
        card.ability.extra.original_eternal = bc[1].ability.extra.original_eternal
        card.ability.extra.original_perishable = bc[1].ability.extra.original_perishable
        card.ability.extra.original_rental = bc[1].ability.extra.original_rental
      end
    end

    -- in either case, disable
    G.GAME.modifiers.enable_eternals_in_shop = nil
    G.GAME.modifiers.enable_perishables_in_shop = nil
    G.GAME.modifiers.enable_rentals_in_shop = nil
  end,
  remove_from_deck = function (self, card, from_debuff)
    local bc = SMODS.find_card("j_tboj_black_candle")
    if (from_debuff and #bc == 1) or ((not from_debuff) and #bc == 0) then -- only do so if you don't have another active black candle
      if card.ability.extra.original_eternal then G.GAME.modifiers.enable_eternals_in_shop = card.ability.extra.original_eternal end
      if card.ability.extra.original_perishable then G.GAME.modifiers.enable_perishables_in_shop = card.ability.extra.original_perishable end
      if card.ability.extra.original_rental then G.GAME.modifiers.enable_rentals_in_shop = card.ability.extra.original_rental end
    end
  end,
  attributes = {"joker", "passive"}
}

-- Proptosis
SMODS.Joker {
  key = "proptosis",
  pos = {x = 5, y = 17},
  config = {extra = {Xmult_multi = 3}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.Xmult_multi}}
  end,
  rarity = 2,
  cost = 7,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      for k, v in ipairs(G.play.cards) do
        if context.other_card == v and card.ability.extra.Xmult_multi / k ~= 1 then
          return {
            xmult = card.ability.extra.Xmult_multi / k
          }
        end
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"xmult", "position"},
  tboj_artist = "Maelmc",
}

-- Missing Page 2
-- Clear Rune
-- Smart Fly
SMODS.Joker {
  key = "smart_fly",
  pos = {x = 8, y = 17},
  config = {extra = {mult_mod = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult_mod}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play and context.other_card:is_suit("Diamonds") then
      return {
        mult = card.ability.extra.mult_mod * #G.hand.cards
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_fly", "tboj_familiar", "mult", "suit", "diamonds"}
}

-- Dry Baby
-- Juicy Sack
SMODS.Joker {
  key = "juicy_sack",
  pos = {x = 10, y = 17},
  config = {extra = {num = 1, den = 2}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue + 1] = G.P_CENTERS.spiderfly_tboj_blue_spider
    local num, den = SMODS.get_probability_vars(card, card.ability.extra.num, card.ability.extra.den, "tboj_juicy_sack")
    return {vars = {num, den}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and not context.end_of_round and context.cardarea == G.hand and context.other_card.config.center == G.P_CENTERS.c_base then
      if SMODS.pseudorandom_probability(card, "tboj_juicy_sack", card.ability.extra.num, card.ability.extra.den, "tboj_juicy_sack") then
        local _card = SMODS.create_card {
            set = "tboj_spiderfly",
            key = "spiderfly_tboj_blue_spider",
            area = G.tboj_spiders
          }
        _card.states.visible = nil
        _card:add_to_deck()
        G.tboj_spiders:emplace(_card)

        return {
          message = localize('tboj_spiders_ex'),
          func = function()
            G.E_MANAGER:add_event(Event({
              func = function()
                _card:start_materialize()
                return true
              end
            }))
          end
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "chance", "tboj_spider", "generation"}
}

-- Robo-Baby 2.0
-- Rotten Baby
-- Headless Baby
SMODS.Joker {
  key = "headless_baby",
  pos = {x = 13, y = 17},
  config = {extra = {mult = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.hand and not context.end_of_round and (not context.other_card:is_face()) then
      context.other_card.ability.perma_mult = (context.other_card.ability.perma_mult or 0) + card.ability.extra.mult
      return {
        message = localize('k_upgrade_ex')
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "tboj_familiar", "mult", "perma_bonus", "modify_card"}
}

-- Leech
SMODS.Joker {
  key = "leech",
  pos = {x = 14, y = 17},
  config = {extra = {mult_mod = 3, mult = 0}},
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
     if context.joker_main then
      return {
        mult = card.ability.extra.mult
      }
    end

    if context.remove_playing_cards and not context.blueprint then
      for _, _ in ipairs(context.removed) do
        SMODS.scale_card(card, {
          ref_value = 'mult',
          scalar_value = 'mult_mod',
          message_colour = G.C.MULT
        })
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "mult", "scaling"}
}