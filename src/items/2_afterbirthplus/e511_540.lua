-- Angry Fly
-- Black Hole
-- Bozo
SMODS.Joker {
  key = "bozo",
  pos = {x = 2, y = 34 },
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = G.P_CENTERS.m_tboj_poop
    if not card.edition or (card.edition and not card.edition.polychrome) then
      info_queue[#info_queue+1] = G.P_CENTERS.e_polychrome
    end
    return {vars = {}}
  end,
  rarity = 1,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  enhancement_gate = "m_tboj_poop",
  calculate = function(self, card, context)
    if context.first_hand_drawn and not context.blueprint then
      local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
      juice_card_until(card, eval, true)
    end
    if context.before and G.GAME.current_round.hands_played == 0 and #context.full_hand == 1 and not context.blueprint then
      context.full_hand[1]:set_edition("e_polychrome",true)
      G.E_MANAGER:add_event(Event({
        func = function()
          context.full_hand[1]:juice_up()
          return true
        end
      }))
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"enhancements", "editions", "tboj_poop", "modify_card"},
}

-- Broken Modem
-- 515
-- 516
-- Fast Bombs
-- Buddy in a Box
-- Lil Delirium
-- Jumper Cables
-- Coupon
-- Telekinesis
-- Moving Box
-- Technology Zero
-- Leprosy
-- 7 seals
local seal_to_locust = {
  Red = "red",
  Gold = "yellow",
  Purple = "black",
  Blue = "green",
  tboj_white = "white",
}

SMODS.Joker {
  key = "7_seals",
  pos = {x = 0, y = 35 },
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    return {vars = {}}
  end,
  rarity = 2,
  cost = 7,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
    if context.discard and not context.blueprint and context.other_card:get_id() == 7 then
      local _seal = SMODS.poll_seal({type_key = "tboj_7_seals", guaranteed = true})
      context.other_card:set_seal(_seal)
      G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.4,
        func = function()
          local _locust = seal_to_locust[_seal]
          local _key
          if _locust then
            _key = "spiderfly_tboj_".._locust.."_locust"
          else
            _key = SMODS.poll_object {
              type = "tboj_spiderfly",
              attributes = {"tboj_locust"},
              allow_duplicates = true,
              rarity = false,
            }
          end
          play_sound('timpani')
          card:juice_up()
          local _card = SMODS.add_card {
            set = "tboj_spiderfly",
            key = _key,
            area = G.tboj_flies
          }
          return true
        end
      }))
      return nil, true
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_angel", "tboj_devil", "tboj_familiar", "seals", "seven", "modify_card", "discard"},
  tboj_artist = "Maelmc",
}

-- Mr. ME!
-- Angelic Prism
SMODS.Joker {
  key = "angelic_prism",
  pos = {x = 2, y = 35 },
  config = {extra = {repetitions = 1, unique_suits = 4}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.repetitions, card.ability.extra.unique_suits}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.repetition and context.cardarea == G.play and TBOJ.count_unique_suits(context.full_hand) >= card.ability.extra.unique_suits then
      return {
        repetitions = card.ability.extra.repetitions
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_angel", "suit", "retrigger"}
}

-- Pop!
-- Death's List
SMODS.Joker {
  key = "death_list",
  pos = {x = 4, y = 35 },
  config = {extra = {chips = 0, chip_mod = 20, contained = false}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.chip_mod, localize((G.GAME.current_round.tboj_death_list_card1 or {}).rank or 'Ace', 'ranks'), card.ability.extra.chips}}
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
        chips = card.ability.extra.chips,
      }
    end

    if context.end_of_round and context.game_over == false and context.main_eval then
      local contained = false
      for _, v in pairs (context.scoring_hand) do
        if v:get_id() == G.GAME.current_round.tboj_death_list_card1.id then contained = true break end
      end
      if contained then
        if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
          G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
          G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
              G.GAME.consumeable_buffer = 0
              play_sound('timpani')
              SMODS.add_card({ set = "tboj_Loot", key_append = "tboj_death_list" })
              SMODS.calculate_effect({message = localize('tboj_plus_loot'), colour = G.C.TBOJ.LOOT}, card)
              return true
            end
          }))
        end
        if not context.blueprint then
          SMODS.scale_card(card, {
            ref_value = 'chips',
            scalar_value = 'chip_mod',
          })
        end
        return nil, true
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "scaling", "chips", "rank", "generation"}
}

-- Haemolacria
-- Lachryphagy
-- Trisagion
SMODS.Joker {
  key = "trisagion",
  pos = {x = 7, y = 35},
  config = {extra = {mult = 3, chips = 30, money = 3}},
  loc_vars = function(self, info_queue, card)
    return {vars = { card.ability.extra.mult, card.ability.extra.chips, card.ability.extra.money }}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      if #context.scoring_hand == 3 then
        local all_three = true
        for _, v in pairs (context.scoring_hand) do
          if v:get_id() ~= 3 then all_three = false break end
        end
        if all_three then
          return {
            mult = card.ability.extra.mult,
            chips = card.ability.extra.chips,
            dollars = card.ability.extra.money
          }
        end
      end
      if context.other_card:get_id() == 3 then
        local which = pseudorandom('tboj_trisagion', 1, 3)
        if which == 1 then
          return {
            mult = card.ability.extra.mult,
          }
        elseif which == 2 then
          return {
            chips = card.ability.extra.chips,
          }
        else
          return {
            dollars = card.ability.extra.money,
          }
        end
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_angel", "chips", "mult", "economy", "rank", "six"}
}

-- Schoolbag
SMODS.Joker {
  key = "schoolbag",
  pos = {x = 8, y = 35},
  config = {extra = {active_limit = 1}},
  loc_vars = function(self, info_queue, card)
		return {vars = {card.ability.extra.active_limit}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  blueprint_compat = false,
  add_to_deck = function(self, card, from_debuff)
    local add = card.ability.extra.active_limit
    G.E_MANAGER:add_event(Event({func = function()
      G.tboj_Actives.config.card_limit = G.tboj_Actives.config.card_limit + add
      return true end }))
  end,
  remove_from_deck = function(self, card, from_debuff)
    local remove = card.ability.extra.active_limit
    G.E_MANAGER:add_event(Event({func = function()
      G.tboj_Actives.config.card_limit = G.tboj_Actives.config.card_limit - remove

      G.E_MANAGER:add_event(Event({func = function()
        local not_neg = {}
        for _, v in pairs(G.tboj_Actives.cards) do
          if not v.edition or (v.edition and not v.edition.negative) then
            table.insert(not_neg,v)
          end
        end
        if #not_neg > 0 and #not_neg > G.tboj_Actives.config.card_limit then
          local target = pseudorandom_element(not_neg,"schoolbag")
          SMODS.destroy_cards(target, {bypass_eternal = true})
        end
        return true end
      }))

      return true end
    }))
  end,
  attributes = {"passive"},
}

-- Marbles
-- Mystery Egg
-- Flat Stone
SMODS.Joker {
  key = "flat_stone",
  pos = {x = 14, y = 35},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    return {vars = {}}
  end,
  rarity = 1,
  cost = 3,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
    if context.modify_scoring_hand and not context.blueprint then
      if TBOJ.table_contains(context.scoring_hand, context.other_card) then
        return {
          remove_from_hand = true
        }
      else
        return {
          add_to_hand = true
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"passive"},
}