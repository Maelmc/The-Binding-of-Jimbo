-- ID 61 doesnt exist
-- Charm of the Vampire
SMODS.Joker {
  key = "charm_of_the_vampire",
  pos = {x = 1, y = 4},
  config = {extra = {mult = 0, mult_mod = 3}},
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
        mult = card.ability.extra.mult,
      }
    end

    if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
      SMODS.scale_card(card, {
        ref_value = 'mult',
        scalar_value = 'mult_mod',
      })
      return nil, true
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"mult", "scaling"}
}

-- The Battery
SMODS.Joker {
  key = "the_battery",
  pos = {x = 2, y = 4},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    return {vars = {}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"passive"}
}

-- Steam Sale
SMODS.Joker {
  key = "steam_sale",
  pos = {x = 3, y = 4},
  config = {extra = {money = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.money}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
  end,
  add_to_deck = function (self, card, from_debuff)
    G.GAME.steam_sale = (G.GAME.steam_sale or 0) + card.ability.extra.money
    G.GAME.round_resets.reroll_cost = G.GAME.round_resets.reroll_cost - card.ability.extra.money
    G.GAME.current_round.reroll_cost = math.max(0, G.GAME.current_round.reroll_cost - card.ability.extra.money)
    G.E_MANAGER:add_event(Event({func = function()
      for _, v in pairs(G.I.CARD) do
        if v.set_cost then v:set_cost() end
      end
      return true end
    }))
  end,
  remove_from_deck = function(self, card, from_debuff)
    G.GAME.steam_sale = G.GAME.steam_sale - card.ability.extra.money
    G.GAME.round_resets.reroll_cost = G.GAME.round_resets.reroll_cost + card.ability.extra.money
    G.GAME.current_round.reroll_cost = math.max(0, G.GAME.current_round.reroll_cost + card.ability.extra.money)
    G.E_MANAGER:add_event(Event({func = function()
      for _, v in pairs(G.I.CARD) do
        if v.set_cost then v:set_cost() end
      end
      return true end
    }))
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"passive", "economy"}
}

-- Anarchist Cookbook
-- The Hourglass
-- Sister Maggy
SMODS.Joker {
  key = "sister_maggy",
  pos = {x = 6, y = 4},
  config = {extra = {mult = 6}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult}}
  end,
  rarity = 1,
  cost = 3,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.joker_main then
      return {
        colour = G.C.MULT,
        mult = card.ability.extra.mult,
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_familiar", "mult"}
}

-- Technology
-- Chocolate Milk
SMODS.Joker {
  key = "chocolate_milk",
  pos = {x = 8, y = 4},
  config = {extra = {Xmult = 1, Xmult_mod = 0.4}},
  loc_vars = function(self, info_queue, card)
    return {vars = { card.ability.extra.Xmult_mod, card.ability.extra.Xmult }}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.scoring_hand and context.joker_main and TBOJ.is_rightmost(card) then
      return {
        xmult = card.ability.extra.Xmult
      }
    end

    if context.after and context.cardarea == G.jokers and not context.blueprint then
      if TBOJ.is_rightmost(card) then
        card.ability.extra.Xmult = 1
        return {
          message = localize('k_reset'),
          colour = G.C.RED
        }
      else
        SMODS.scale_card(card, {
          ref_value = 'Xmult',
          scalar_value = 'Xmult_mod',
        })
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"xmult", "scaling", "reset", "position"}
}

-- Growth Hormones
-- Mini Mush
-- Rosary
-- Cube of Meat
SMODS.Joker {
  key = "cube_of_meat",
  pos = {x = 0, y = 0},
  config = {extra = {mult = 4, mult2 = 15, Xmult = 2, Xmult2 = 4, stage = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.mult, card.ability.extra.mult2, card.ability.extra.Xmult, card.ability.extra.Xmult2, card.ability.extra.stage}}
  end,
  rarity = 1,
  cost = 4,
  atlas = "multisprites",
  perishable_compat = false,
  eternal_compat = false,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.scoring_hand and context.joker_main then
      if card.ability.extra.stage == 1 then
        return {
          mult = card.ability.extra.mult
        }
      elseif card.ability.extra.stage == 2 then
        return {
          mult = card.ability.extra.mult2
        }
      elseif card.ability.extra.stage == 3 then
        return {
          xmult = card.ability.extra.Xmult
        }
      elseif card.ability.extra.stage == 4 then
        return {
          xmult = card.ability.extra.Xmult2
        }
      end
    end
  end,
  add_to_deck = function(self, card, from_debuff)
    if not from_debuff then
      for _, v in ipairs(G.jokers.cards) do
        if v.config.center.key == "j_tboj_cube_of_meat" and v ~= card and v.ability.extra.stage < 4 then
          v.ability.extra.stage = v.ability.extra.stage + 1
          self:set_sprites(v)
          SMODS.destroy_cards(card,{bypass_eternal = true})
          SMODS.calculate_effect({message = localize('k_upgrade_ex'), colour = G.C.MULT}, v)
          return
        end
      end
    end
  end,
  in_pool = function (self, args)
    return true, {allow_duplicates = true}
  end,
  set_sprites = function(self,card,front)
    if not (TBOJ.is_in_collection(card) and not card.discovered) then
      card.children.center:set_sprite_pos({x = (card.ability and card.ability.extra and card.ability.extra.stage or 1) - 1, y = 0})
    end
  end,
  attributes = {"tboj_familiar", "mult", "xmult"}
}

-- A Quarter
SMODS.Joker {
  key = "a_quarter",
  pos = {x = 14, y = 4},
  config = {extra = {money = 25}},
  loc_vars = function(self, info_queue, card)
    return {vars = { card.ability.extra.money }}
  end,
  rarity = 2,
  cost = 1,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = false,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.selling_self then
      return {
        dollars = card.ability.extra.money
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "on_sell", "economy"}
}

-- PHD
-- X-Ray Vision
SMODS.Joker {
  key = "x_ray_vision",
  pos = {x = 0, y = 5},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
  end,
  rarity = 1,
  cost = 4,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = false,
  calculate = function(self, card, context)
    if context.stay_flipped and context.to_area == G.hand then
      return {
          prevent_stay_flipped = true
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"economy"}
}

-- My Little Unicorn
TBOJ.Active {
  key = "my_little_unicorn",
  pos = { x = 1, y = 5 },
  --rarity = "Rare",
  cost = 8,
  config = {extra = {max_highlighted = 1, max_charge = 3, curr_charge = 3}},
  loc_vars = function(self, info_queue, card)
    if not card.edition or (card.edition and not card.edition.polychrome) then
      info_queue[#info_queue+1] = G.P_CENTERS.e_polychrome
    end
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and G.hand and #G.hand.highlighted > 0 and #G.hand.highlighted <= card.ability.extra.max_highlighted
  end,
  use = function(self, card, area, copier)
    local target = G.hand.highlighted[1]
    target:set_edition("e_polychrome",true)
    card:juice_up(0.3, 0.5)
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"editions", "modify_card"}
}

-- Book of Revelations
TBOJ.Active {
  key = "book_of_revelations",
  pos = { x = 2, y = 5 },
  cost = 5,
  config = {extra = {max_charge = 1, curr_charge = 1}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue + 1] = G.P_CENTERS.c_tboj_soul_heart
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit
  end,
  use = function(self, card, area, copier)
    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
        G.E_MANAGER:add_event(Event({
          func = (function()
            G.E_MANAGER:add_event(Event({
              func = (function()
                play_sound('timpani')
                SMODS.add_card({ set = "tboj_Loot", key = "c_tboj_soul_heart" })
                card:juice_up(0.3, 0.5)
                G.GAME.consumeable_buffer = 0
                return true
              end)
            }))
            SMODS.calculate_effect({ message = localize('tboj_plus_loot'), colour = G.C.TBOJ.LOOT }, card)
            return true
          end)
        }))
  end,
  keep_on_use = function(self, card)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_angel", "tboj_book", "generation"}
}

-- The Mark
SMODS.Joker {
  key = "the_mark",
  pos = {x = 3, y = 5},
  config = {extra = {mult = 6, Xmult_multi = 1.6}},
  loc_vars = function(self, info_queue, card)
    return {vars = { card.ability.extra.mult, card.ability.extra.Xmult_multi }}
  end,
  rarity = 1,
  cost = 4,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      if #context.scoring_hand == 3 then
        local all_six = true
        for _, v in pairs (context.scoring_hand) do
          if v:get_id() ~= 6 then all_six = false break end
        end
        if all_six then
          return {
            mult = card.ability.extra.mult,
            xmult = card.ability.extra.Xmult_multi
          }
        end
      end
      if context.other_card:get_id() == 6 then
        return {
          mult = card.ability.extra.mult,
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "mult", "xmult", "six"}
}

-- The Pact
SMODS.Joker {
  key = "the_pact",
  pos = {x = 4, y = 5},
  config = {extra = {chips = 100, mult = 20}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.chips, card.ability.extra.mult}}
  end,
  rarity = 3,
  cost = 8,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.joker_main then
      return {
        chips = card.ability.extra.chips,
        mult = card.ability.extra.mult
      }
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "mult", "chips"}
}

-- Dead Cat
SMODS.Joker {
  key = "dead_cat",
  pos = {x = 5, y = 5},
  config = {extra = {remaining = 9}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.remaining}}
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = false,
  blueprint_compat = false,
  calculate = function(self, card, context)
    if context.end_of_round and context.game_over and context.main_eval then
      if G.GAME.chips / G.GAME.blind.chips >= 0.75 then -- See note about Talisman compatibility on the wiki
        G.E_MANAGER:add_event(Event({
          func = function()
            G.hand_text_area.blind_chips:juice_up()
            G.hand_text_area.game_chips:juice_up()
            play_sound('tarot1')
            if card.ability.extra.remaining == 1 then
              SMODS.destroy_cards(card,{bypass_eternal = true})
            else
              card.ability.extra.remaining = card.ability.extra.remaining - 1
            end
            return true
        end
        }))
        return {
          message = localize('k_saved_ex'),
          saved = localize('tboj_saved_by')..' '..(G.localization.descriptions.Joker[card.config.center.key].name),
          colour = G.C.RED
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"prevents_death", "tboj_guppy"}
}

-- Lord of the Pit
SMODS.Joker {
  key = "lord_of_the_pit",
  pos = {x = 6, y = 5},
  config = {extra = {money = 3, curr_draw = 0, to_draw = 12}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.money, card.ability.extra.to_draw, card.ability.extra.curr_draw}}
  end,
  rarity = 1,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.hand_drawn or context.other_drawn then
      if not card.ability.extra.processing then
        card.ability.extra.processing = true
        card.ability.extra.curr_draw = card.ability.extra.curr_draw + (context.hand_drawn and #context.hand_drawn or #context.other_drawn)
      end
      local real_curr = card.ability.extra.curr_draw

      if not context.blueprint then -- only change the counter after all blueprints proc
        G.E_MANAGER:add_event(Event({
          func = function()
            card.ability.extra.curr_draw = real_curr
            card.ability.extra.processing = nil
            return true
          end
        }))
      end

      if real_curr >= card.ability.extra.to_draw then
				local earned = card.ability.extra.money * (math.floor(real_curr/card.ability.extra.to_draw))
        real_curr = card.ability.extra.curr_draw % card.ability.extra.to_draw
        return {
          dollars = earned
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"tboj_devil", "economy"}
}
-- The Nail
-- We Need To Go Deeper!
-- Deck of Cards
TBOJ.Active {
  key = "deck_of_cards",
  pos = { x = 9, y = 5 },
  --rarity = "Uncommon",
  cost = 6,
  config = {extra = {max_charge = 1, curr_charge = 1}},
  loc_vars = function(self, info_queue, card)
    return {vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}}
  end,
  calculate = function(self, card, context)
    TBOJ.eor_charge(card,context)
  end,
  can_use = function(self, card)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit
  end,
  use = function(self, card, area, copier)
    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
    G.E_MANAGER:add_event(Event({
      trigger = 'after',
      delay = 0.4,
      func = function()
        G.GAME.consumeable_buffer = 0
        play_sound('timpani')
        SMODS.add_card({ set = 'Tarot', key_append = "tboj_deck_of_cards" })
        SMODS.calculate_effect({message = localize('k_plus_tarot'), colour = G.C.PURPLE}, card)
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
  attributes = {"tarot", "generation"}
}

-- Little Chubby
-- Spider Bite
-- The Small Rock
SMODS.Joker {
  key = "the_small_rock",
  pos = {x = 14, y = 5},
  config = {extra = {mult_mod = 10}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = G.P_CENTERS.m_stone
    return {vars = {card.ability.extra.mult_mod}}
  end,
  rarity = 2,
  cost = 5,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  enhancement_gate = "m_stone",
  calculate = function(self, card, context)
    if context.individual and context.cardarea == G.play then
      if SMODS.has_enhancement(context.other_card, "m_stone") then
        return {
          mult = card.ability.extra.mult_mod
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"mult", "enhancements"}
}