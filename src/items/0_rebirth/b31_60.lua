-- Mom's Lipstick
-- Wire Coat Hanger
-- The Bible
TBOJ.Active {
  key = "the_bible",
  pos = { x = 2, y = 2 },
  cost = 4,
  config = {extra = {h_size = 2, max_charge = 2, curr_charge = 2}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge, card.ability.extra.h_size}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.STATE == G.STATES.SELECTING_HAND
  end,
  use = function(self, card, area, copier)
    G.hand:change_size(card.ability.extra.h_size)
    G.GAME.round_resets.temp_handsize = (G.GAME.round_resets.temp_handsize or 0) + card.ability.extra.h_size
    SMODS.calculate_effect({message = localize({
      type = "variable",
      key = "a_handsize",
      vars = { card.ability.extra.h_size },
    })}, card)
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_book", "tboj_angel", "hand_size"}
}

-- The Book of Belial
TBOJ.Active {
  key = "the_book_of_belial",
  pos = { x = 3, y = 2 },
  --rarity = "Common",
  cost = 5,
  config = {extra = {max_highlighted = 1, mult = 4, max_charge = 1, curr_charge = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge, card.ability.extra.mult, card.ability.extra.max_highlighted}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.hand and #G.hand.highlighted > 0 and #G.hand.highlighted <= card.ability.extra.max_highlighted
  end,
  use = function(self, card, area, copier)
    for i = 1, math.min(#G.hand.highlighted, card.ability.extra.max_highlighted) do
      local target = G.hand.highlighted[i]
      target.ability.perma_mult = (target.ability.perma_mult or 0) + card.ability.extra.mult
      SMODS.calculate_effect({message = localize('k_upgrade_ex'), colour = G.C.MULT}, target)
    end
    card:juice_up(0.3, 0.5)
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_book", "tboj_devil", "perma_bonus", "modify_card"}
}

-- The Necronomicon
-- The Poop
TBOJ.Active {
  key = "the_poop",
  pos = { x = 5, y = 2 },
  cost = 4,
  config = {extra = {max_highlighted = 1, max_charge = 1, curr_charge = 1}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue + 1] = G.P_CENTERS.m_tboj_poop
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge, card.ability.extra.max_highlighted}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.hand and #G.hand.highlighted > 0 and #G.hand.highlighted <= card.ability.extra.max_highlighted
  end,
  use = function(self, card, area, copier)
    TBOJ.juice_flip_highlighted(card)
    for i = 1, #G.hand.highlighted do
      G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.1,
        func = function()
          G.hand.highlighted[i]:set_ability("m_tboj_poop")
          return true
        end
      }))
    end
    TBOJ.juice_flip_highlighted(card, true)
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_poop", "enhancements", "modify_card"},
}

-- Mr. Boom
TBOJ.Active {
  key = "mr_boom",
  pos = { x = 6, y = 2 },
  cost = 6,
  config = {extra = {max_charge = 1, curr_charge = 1, Xmult = 2, active = false, no_juice = true}},
  loc_vars = function(self, info_queue, card)
    return {vars = {
      card.ability.extra.curr_charge, card.ability.extra.max_charge, card.ability.extra.Xmult, card.ability.extra.active and localize("tboj_Active") or localize("tboj_inactive")
    }}
  end,
  calculate = function(self, card, context)
    if context.scoring_hand and context.joker_main then
      if card.ability.extra.active then
        card.ability.extra.active = false
        card.ability.extra.curr_charge = 0
        return {
          xmult = card.ability.extra.Xmult
        }
      end
    end
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= 0 and not card.ability.extra.active
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = true
    local eval = function(card) return card.ability.extra.active end
    juice_card_until(card, eval, true)
  end,
  remove_from_deck = function(self, card, from_debuff)
    card.ability.extra.active = false
  end,
  manual_deplete_charges = true,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"xmult"}
}

-- Tammy's Head
-- Mom's Bra
-- Kamikaze!
-- Mom's Pad
-- Bob's Rotten Head
-- ID 43 doesnt exist
-- Teleport!
-- Yum Heart
-- Lucky Foot
SMODS.Joker {
  key = "lucky_foot",
  pos = {x = 0, y = 3},
  config = {extra = {plus_odds = 1}},
  loc_vars = function(self, info_queue, center)
    info_queue[#info_queue + 1] = G.P_CENTERS.c_tboj_pill
    return {vars = {center.ability.extra.plus_odds}}
  end,
  rarity = 2,
  cost = 4,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
    if context.fix_probability and not context.blueprint and context.identifier == "tboj_pill" then
      return {
        numerator = 0,
      }
    end
    if context.mod_probability and not context.blueprint then
      return {
        numerator = context.numerator + card.ability.extra.plus_odds
      }
    end
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"mod_chance", "passive"}
}

-- Doctor's Remote
-- Cupid's Arrow
-- Shoot da Whoop!
-- Steven
SMODS.Joker {
  key = "steven",
  pos = {x = 4, y = 3},
  config = {extra = {Xmult = 2}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.Xmult}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.joker_main and #context.full_hand > #context.scoring_hand then
      return {
        xmult = card.ability.extra.Xmult,
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"xmult"}
}

-- Pentagram
SMODS.Joker {
  key = "pentagram",
  pos = {x = 5, y = 3},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    return {vars = {}}
  end,
  rarity = 2,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "passive"}
}

-- Dr. Fetus
-- Magneto
-- Treasure Map
-- Mom's Eye
-- Lemon Mishap
-- Distant Admiration
SMODS.Joker {
  key = "distant_admiration",
  pos = {x = 11, y = 3},
  config = {extra = {mult = 6}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult}}
  end,
  rarity = 1,
  cost = 4,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      local third = context.scoring_hand[1] or {}
      local fourth = context.scoring_hand[2] or {}
      if context.other_card == third or context.other_card == fourth then
        return {
          mult = card.ability.extra.mult,
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "tboj_fly", "mult", "position"}
}

-- Book of Shadows
-- ID 59 doesnt exist
-- The Ladder