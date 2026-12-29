local tboj_delirious_bosses = {"ox", "house", "club", "fish", "window", "hook", "manacle", "wall", "wheel", "arm", "psychic", "goad", "water", "serpent", "pillar", "eye", "mouth", "plant", "needle", "head", "tooth", "mark", "flint", "heart", "bell", "acorn", "leaf", "vessel", "monstro", "siren", "bloat", "clog", "mom", "ultra_greed", "rag_man"}

-- doesnt work if it's not global fsr
tboj_delirious_effects = {
  delirious = {
    soul_pos = {x = 1, y = 0},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
    end
  },
  ox = {
    soul_pos = {x = 2, y = 0},
    extra = {money = 4},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.money}
    end,
    calculate = function(self, card, context, form)
      if context.before then
        local _handname, _played, _order = 'High Card', -1, 100
        for k, v in pairs(G.GAME.hands) do
          if v.played > _played or (v.played == _played and _order > v.order) then
            _played = v.played
            _handname = k
          end
        end
        if context.scoring_name == _handname then
          local extra = tboj_delirious_effects[form].extra
          return {
            dollars = extra.money
          }
        end
      end
    end
  },
  house = {
    soul_pos = {x = 3, y = 0},
    extra = {Xmult = 3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.stay_flipped and context.to_area == G.hand and
        G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0 then
        return {
            stay_flipped = true
        }
      end

      if context.joker_main and G.GAME.current_round.hands_played == 0 then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end
    end
  },
  club = {
    soul_pos = {x = 4, y = 0},
    extra = {mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play and context.other_card:is_suit("Clubs") then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end
    end
  },
  fish = {
    soul_pos = {x = 5, y = 0},
    extra = {Xmult = 3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.press_play then card.ability.extra.prepped = true end

      if context.stay_flipped and context.to_area == G.hand and card.ability.extra.prepped then
        G.E_MANAGER:add_event(Event({
          func = function()
            card.ability.extra.prepped = nil
            return true
          end
        }))
        return {
            stay_flipped = true
        }
      end

      if context.joker_main and G.GAME.current_round.hands_played > 0 then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end

      if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
        card.ability.extra.prepped = nil
      end
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      card.ability.extra.prepped = nil
    end,
  },
  window = {
    soul_pos = {x = 6, y = 0},
    extra = {mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play and context.other_card:is_suit("Diamonds") then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end
    end
  },
  hook = {
    soul_pos = {x = 7, y = 0},
    extra = {add = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.add}
    end,
    calculate = function(self, card, context, form)
      -- taken from Pokermon's Zangoose
      if context.press_play then
        local extra = tboj_delirious_effects[form].extra
        G.E_MANAGER:add_event(Event({ func = function()
          local hand_cards = {}
          for _, v in pairs(G.hand.cards) do
            if not v.highlighted and not v.tboj_delirious_hook then hand_cards[#hand_cards+1] = v end
          end

          pseudoshuffle(hand_cards, 'tboj_delirious_hook')
          local amount_to_add = math.min(extra.add, #hand_cards)

          for i = 1, amount_to_add do
            local other_card = hand_cards[i]
            draw_card(G.hand, G.play, i*100/amount_to_add, 'up', nil, other_card)
            other_card.tboj_delirious_hook = true
          end

          if amount_to_add > 0 then
            SMODS.calculate_effect({message = localize('tboj_delirious_ex')}, card)
          end
        return true end }))
      end

      if context.modify_scoring_hand and context.other_card.tboj_delirious_hook then
        context.other_card.tboj_delirious_hook = nil
        return {add_to_hand = true}
      end
    end
  },
  manacle = {
    soul_pos = {x = 8, y = 0},
    extra = {h_size = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.h_size}
    end,
    add_to_deck = function(self, card, from_debuff, form)
      local extra = tboj_delirious_effects[form].extra
      G.hand:change_size(extra.h_size)
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      local extra = tboj_delirious_effects[form].extra
      G.hand:change_size(-extra.h_size)
    end,
  },
  wall = {
    soul_pos = {x = 9, y = 0},
    extra = {Xmult = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.joker_main then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end
    end
  },
  wheel = {
    soul_pos = {x = 10, y = 0},
    extra = {num = 1, den = 4},
    loc_vars = function(self, info_queue, card, form)
      if not card.edition or (card.edition and not card.edition.foil) then
        info_queue[#info_queue+1] = G.P_CENTERS.e_foil
      end
      if not card.edition or (card.edition and not card.edition.holo) then
        info_queue[#info_queue+1] = G.P_CENTERS.e_holo
      end
      if not card.edition or (card.edition and not card.edition.polychrome) then
        info_queue[#info_queue+1] = G.P_CENTERS.e_polychrome
      end
      local extra = tboj_delirious_effects[form].extra
      local num, den = SMODS.get_probability_vars(card, extra.num, extra.den, "tboj_delirious_wheel")
      return {num, den}
    end,
    calculate = function(self, card, context, form)
      if context.before then
        local targets = SMODS.Edition:get_edition_cards(G.play, true)
        local extra = tboj_delirious_effects[form].extra
        if #targets >= 1 and SMODS.pseudorandom_probability(card, "tboj_delirious_wheel", extra.num, extra.den, "tboj_delirious_wheel") then
          pseudoshuffle(targets)
          local edition = SMODS.poll_edition{key = "tboj_delirious_wheel", guaranteed = true, no_negative = true, options = {"e_polychrome", "e_holo", "e_foil"}}
          targets[1]:set_edition(edition, true)
          return nil, true
        end
      end
    end
  },
  arm = {
    soul_pos = {x = 11, y = 0},
    extra = {num = 1, den = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      local num, den = SMODS.get_probability_vars(card, extra.num, extra.den, "tboj_delirious_arm")
      return {num, den}
    end,
    calculate = function(self, card, context, form)
      if context.before then
        local extra = tboj_delirious_effects[form].extra
        if SMODS.pseudorandom_probability(card, "tboj_delirious_arm", extra.num, extra.den, "tboj_delirious_arm") then
          return {
            level_up = true,
            message = localize('k_level_up_ex')
          }
        end
      end
    end
  },
  psychic = {
    soul_pos = {x = 12, y = 0},
    extra = {count = 5, num = 1, den = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      local num, den = SMODS.get_probability_vars(card, extra.num, extra.den, "tboj_delirious_psychic")
      return {extra.count, num, den}
    end,
    calculate = function(self, card, context, form)
      if context.before and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
        local extra = tboj_delirious_effects[form].extra
        if #context.full_hand >= extra.count and SMODS.pseudorandom_probability(card, "tboj_delirious_psychic", extra.num, extra.den, "tboj_delirious_psychic") then
          G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
          return {
            message = localize('k_plus_tarot'),
            message_card = card,
            func = function()
              G.E_MANAGER:add_event(Event({
                  func = (function()
                      SMODS.add_card {
                        set = 'Tarot',
                        key_append = 'tboj_delirious_psychic'
                      }
                      G.GAME.consumeable_buffer = 0
                      return true
                  end)
              }))
            end
          }
        end
      end
    end
  },
  goad = {
    soul_pos = {x = 13, y = 0},
    extra = {mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play and context.other_card:is_suit("Spades") then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end
    end
  },
  water = {
    soul_pos = {x = 14, y = 0},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
      if context.setting_blind then
        local bp = context.blueprint_card or card
        G.E_MANAGER:add_event(Event({
          func = function()
            local discards = G.GAME.round_resets.discards
            ease_discard(discards, nil, true)
            SMODS.calculate_effect({ message = localize { type = 'variable', key = 'tboj_discards', vars = {discards} } }, bp)
            return true
          end
        }))
      end
    end
  },
  serpent = {
    soul_pos = {x = 0, y = 1},
    extra = {draws = 3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.draws}
    end,
    calculate = function(self, card, context, form)
      if context.press_play or (context.pre_discard and not context.hook) then
        card.ability.extra.prepped = true
      end

      if context.drawing_cards and card.ability.extra.prepped and (G.GAME.current_round.hands_played ~= 0 or G.GAME.current_round.discards_used ~= 0) then
        card.ability.extra.prepped = nil
        local extra = tboj_delirious_effects[form].extra
        return {
            cards_to_draw = context.amount + extra.draws
        }
      end
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      card.ability.extra.prepped = nil
    end,
  },
  pillar = {
    soul_pos = {x = 1, y = 1},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
    end
  },
  eye = {
    soul_pos = {x = 2, y = 1},
    extra = {Xmult_mod = 1},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult_mod}
    end,
    calculate = function(self, card, context, form)
      if context.joker_main then
        local count = 0
        for _, v in pairs(G.GAME.hands) do
          if v.played_this_round > 0 then count = count + 1 end
        end
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult_mod * count
        }
      end
    end
  },
  mouth = {
    soul_pos = {x = 3, y = 1},
    extra = {Xmult_mod = 1},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult_mod}
    end,
    calculate = function(self, card, context, form)
      if context.joker_main then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult_mod * G.GAME.hands[context.scoring_name].played_this_round
        }
      end
    end
  },
  plant = {
    soul_pos = {x = 4, y = 1},
    extra = {mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play and context.other_card:is_face() then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end
    end
  },
  needle = {
    soul_pos = {x = 5, y = 1},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
      if context.setting_blind then
        local bp = context.blueprint_card or card
        G.E_MANAGER:add_event(Event({
          func = function()
            local hands = G.GAME.round_resets.hands
            ease_hands_played(hands, nil, true)
            SMODS.calculate_effect({ message = localize { type = 'variable', key = 'a_hands', vars = {hands} } }, bp)
            return true
          end
        }))
      end
    end
  },
  head = {
    soul_pos = {x = 6, y = 1},
    extra = {mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play and context.other_card:is_suit("Hearts") then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end
    end
  },
  tooth = {
    soul_pos = {x = 7, y = 1},
    extra = {money = 1},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.money}
    end,
    calculate = function(self, card, context, form)
      if context.press_play then
        local extra = tboj_delirious_effects[form].extra
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.2,
            func = function()
                for i = 1, #G.play.cards do
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            G.play.cards[i]:juice_up()
                            return true
                        end,
                    }))
                    ease_dollars(extra.money)
                    delay(0.23)
                end
                return true
            end
        }))
        G.E_MANAGER:add_event(Event({
            trigger = 'immediate',
            func = (function()
                card:juice_up()
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.06 * G.SETTINGS.GAMESPEED,
                    blockable = false,
                    blocking = false,
                    func = function()
                        play_sound('tarot2', 1, 0.4)
                        return true
                    end
                }))
                play_sound('tarot2', 0.76, 0.4)
                return true
            end)
        }))
        delay(0.4)
      end
    end
  },
  mark = {
    soul_pos = {x = 8, y = 1},
    extra = {Xmult = 1.3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.stay_flipped and context.to_area == G.hand and context.other_card:is_face() then
        return {
          stay_flipped = true
        }
      end

      if context.individual and context.cardarea == G.play and context.other_card:is_face() then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end
    end
  },
  flint = {
    soul_pos = {x = 9, y = 1},
    extra = {increase = 1.5},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.increase}
    end,
    calculate = function(self, card, context, form)
      if context.modify_hand then
        local extra = tboj_delirious_effects[form].extra
        mult = mod_mult(math.max(math.floor(mult * extra.increase + 0.5), 1))
        hand_chips = mod_chips(math.max(math.floor(hand_chips * extra.increase + 0.5), 0))
        update_hand_text({ sound = 'chips2', modded = true }, { chips = hand_chips, mult = mult })
      end
    end
  },
  heart = {
    soul_pos = {x = 10, y = 1},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      if not TBOJ.is_in_collection(card) then
        local compatible = G.jokers.cards[#G.jokers.cards] and G.jokers.cards[#G.jokers.cards] ~= card and
            G.jokers.cards[#G.jokers.cards].config.center.blueprint_compat
        local elements = {
            n = G.UIT.C,
            config = { align = "bm", minh = 0.4 },
            nodes = {
                {
                    n = G.UIT.C,
                    config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
                    nodes = {
                        { n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
                    }
                }
            }
        }
        return { elements = {elements} }
      end
    end,
    calculate = function(self, card, context, form)
      local ret = SMODS.blueprint_effect(card, G.jokers.cards[#G.jokers.cards], context)
      if ret then
        ret.colour = G.C.WHITE
      end
      return ret
    end
  },
  bell = {
    soul_pos = {x = 11, y = 1},
    extra = {Xmult = 2},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.hand_drawn then
        local any_forced = nil
        for _, playing_card in ipairs(G.hand.cards) do
          if playing_card.ability.forced_selection then
            any_forced = true
            playing_card.ability.tboj_delirious_bell = true
          end
        end
        if not any_forced then
          G.hand:unhighlight_all()
          local forced_card = pseudorandom_element(G.hand.cards, 'tboj_delirious_bell')
          forced_card.ability.forced_selection = true
          forced_card.ability.tboj_delirious_bell = true
          G.hand:add_to_highlighted(forced_card)
        end
      end

      if context.press_play then
        for _, v in pairs(G.hand.cards) do
          if v.ability.forced_selection then v.ability.tboj_delirious_bell = true end
        end
      end

      if context.modify_scoring_hand and context.other_card.ability.tboj_delirious_bell then
        return {add_to_hand = true}
      end

      if context.individual and context.cardarea == G.play and context.other_card.ability.tboj_delirious_bell then
        local extra = tboj_delirious_effects[form].extra
        local ot = context.other_card
        G.E_MANAGER:add_event(Event({
          func = function()
            ot.ability.tboj_delirious_bell = nil
            return true
          end,
        }))
        return {
          xmult = extra.Xmult
        }
      end
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      for _, v in pairs(G.playing_cards) do
        v.ability.tboj_delirious_bell = nil
        v.ability.forced_selection = nil
      end
    end,
  },
  acorn = {
    soul_pos = {x = 12, y = 1},
    extra = {Xmult = 1.5},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.press_play then
        if #G.hand.highlighted > 0 then
          TBOJ.juice_flip_cards(G.hand.highlighted, card, false)
          G.E_MANAGER:add_event(Event({
              func = function()
                  G.play:shuffle('tboj_delirious_acorn')
                  play_sound('cardSlide1', 0.85)
                  return true
              end,
          }))
          delay(0.15)
          G.E_MANAGER:add_event(Event({
              func = function()
                  G.play:shuffle('tboj_delirious_acorn')
                  play_sound('cardSlide1', 1.15)
                  return true
              end
          }))
          delay(0.15)
          G.E_MANAGER:add_event(Event({
              func = function()
                  G.play:shuffle('tboj_delirious_acorn')
                  play_sound('cardSlide1', 1)
                  return true
              end
          }))
          delay(0.5)
          TBOJ.juice_flip_cards(G.hand.highlighted, card, true)
        end
      end

      if context.individual and context.cardarea == G.play then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end
    end
  },
  leaf = {
    soul_pos = {x = 13, y = 1},
    extra = {joker_plus = 1},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.joker_plus}
    end,
    add_to_deck = function(self, card, from_debuff, form)
      local extra = tboj_delirious_effects[form].extra
      G.jokers:change_size(extra.joker_plus)
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      local extra = tboj_delirious_effects[form].extra
      G.jokers:change_size(-extra.joker_plus)
    end,
  },
  vessel = {
    soul_pos = {x = 14, y = 1},
    extra = {Xmult = 4},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult}
    end,
    calculate = function(self, card, context, form)
      if context.joker_main then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult
        }
      end
    end
  },
  monstro = {
    soul_pos = {x = 0, y = 2},
    extra = {amount = 14, mult = 6},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.amount, extra.mult}
    end,
    calculate = function(self, card, context, form)
      if context.setting_blind then
        local extra = tboj_delirious_effects[form].extra
        local available = {}
        for i, v in ipairs(G.playing_cards) do
          available[i] = v
        end
        pseudoshuffle(available, "tboj_delirious_monstro")
        for i = 1, extra.amount do
          if not available[i] then break end
          available[i].ability.tboj_delirious_monstro = true
        end
      end

      if context.individual and context.cardarea == G.play and context.other_card.ability.tboj_delirious_monstro then
        local extra = tboj_delirious_effects[form].extra
        return {
          mult = extra.mult
        }
      end

      if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
        for _, v in ipairs(G.playing_cards) do
          v.ability.tboj_delirious_monstro = nil
        end
      end
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      if not from_debuff then
        for _, v in ipairs(G.playing_cards) do
          v.ability.tboj_delirious_monstro = nil
        end
      end
    end,
  },
  siren = {
    soul_pos = {x = 1, y = 2},
    extra = {Xmult_multi = 1.3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.Xmult_multi}
    end,
    calculate = function(self, card, context, form)
      if context.other_joker and context.other_joker:has_attribute("tboj_familiar") then
        local extra = tboj_delirious_effects[form].extra
        return {
          xmult = extra.Xmult_multi
        }
      end
    end
  },
  bloat = {
    soul_pos = {x = 2, y = 2},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
      if context.setting_blind then
        local bp = context.blueprint_card or card
        G.E_MANAGER:add_event(Event({
          func = function()
            local hands = math.floor(G.GAME.round_resets.hands / 2)
            ease_hands_played(hands, nil, true)
            local discards = math.floor(G.GAME.round_resets.discards / 2)
            ease_discard(discards, nil, true)
            SMODS.calculate_effect({ message = localize { type = 'variable', key = 'a_hands', vars = {hands} } }, bp)
            return true
          end
        }))
      end
    end
  },
  clog = {
    soul_pos = {x = 3, y = 2},
    extra = {amount = 1},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.amount}
    end,
    calculate = function(self, card, context, form)
      if context.before then
        local leftmost_rank = G.hand.cards[1] and G.hand.cards[1].base.value or nil
        if not leftmost_rank then return end
        local extra = tboj_delirious_effects[form].extra
        local targets = {}

        -- for each played card, determine if it needs to go up or down
        for i, v in ipairs(context.full_hand) do
          local up = 0
          local down = 0

          local curr = v.base.value
          while true do
            if curr == leftmost_rank then break end
            up = up + 1
            curr = TBOJ.get_next_rank{rank = curr}
          end

          local curr = v.base.value
          while true do
            if curr == leftmost_rank then break end
            down = down + 1
            curr = TBOJ.get_previous_rank{rank = curr}
          end

          if up == down and up == 0 then
            targets[i] = "nope"
          elseif up == down then -- only possible with modded ranks
            targets[i] = pseudorandom("tboj_delirious_clog", 0, 1) == 0 and "up" or "down"
          elseif up > down then
            targets[i] = "down"
          else
            targets[i] = "up"
          end
        end

        TBOJ.juice_flip_cards(context.full_hand, card, false)
        for i, v in ipairs(context.full_hand) do
          G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.1,
            func = function()
              if targets[i] == "up" then
                assert(SMODS.modify_rank(context.full_hand[i], extra.amount))
              elseif targets[i] == "down" then
                assert(SMODS.modify_rank(context.full_hand[i], -extra.amount))
              end
              return true
            end
          }))
        end
        TBOJ.juice_flip_cards(context.full_hand, card, true)

        SMODS.calculate_effect({message = localize('tboj_delirious_ex')}, card)

        return nil, true
      end
    end
  },
  mom = {
    soul_pos = {x = 4, y = 2},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      return {}
    end,
    calculate = function(self, card, context, form)
      if context.first_hand_drawn and not context.blueprint then
          local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
          juice_card_until(card, eval, true)
      end
      if context.before and G.GAME.current_round.hands_played == 0 then
          local card_copied = SMODS.copy_card(context.scoring_hand[1], { area = G.hand })
          card_copied.states.visible = nil

          G.E_MANAGER:add_event(Event({
              func = function()
                  card_copied:start_materialize()
                  return true
              end
          }))
          return {
              message = localize('k_copied_ex'),
              colour = G.C.CHIPS,
              playing_cards_created = { card_copied }
          }
      end
    end
  },
  ultra_greed = {
    soul_pos = {x = 5, y = 2},
    extra = {money = 3},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      return {extra.money}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == G.play then
        local extra = tboj_delirious_effects[form].extra
        G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + extra.money
        G.E_MANAGER:add_event(Event({
          func = function()
            G.GAME.dollar_buffer = 0
            return true
          end
        }))
        return {
          dollars = extra.money
        }
      end
    end
  },
  rag_man = {
    soul_pos = {x = 6, y = 2},
    extra = {},
    loc_vars = function(self, info_queue, card, form)
      local extra = tboj_delirious_effects[form].extra
      info_queue[#info_queue + 1] = G.P_CENTERS.spiderfly_tboj_blue_spider
      return {}
    end,
    calculate = function(self, card, context, form)
      if context.individual and context.cardarea == "unscored" then
        if card.ability.prepped then
          card.ability.prepped = nil
          local spider = SMODS.create_card {
            set = "tboj_spiderfly",
            key = "spiderfly_tboj_blue_spider",
            area = G.tboj_spiders
          }

          spider.states.visible = nil
          spider:add_to_deck()
          G.tboj_spiders:emplace(spider)

          return {
            func = function()
              SMODS.calculate_effect({message = localize('tboj_spiders_ex')}, context.other_card)
              G.E_MANAGER:add_event(Event({
                func = function()
                  spider:start_materialize()
                  return true
                end
              }))
            end
          }
        else
          card.ability.prepped = true
          return nil, true
        end
      end
    end,
    remove_from_deck = function(self, card, from_debuff, form)
      if not from_debuff then
        card.ability.prepped = nil
      end
    end,
  }
}

-- Delirious
TBOJ.Active {
  weight = 4, -- this active is very strong so it gets a 60% weight reduction just like in isaac
  key = "delirious",
  pos = {x = 0, y = 0},
  soul_pos = {x = 1, y = 0},
  atlas = "delirious",
  cost = 7,
  config = {extra = {max_charge = 3, curr_charge = 3, current_form = "delirious"}},
  loc_vars = function(self, info_queue, card)
    local form = card.ability.extra.current_form
    local vars = {card.ability.extra.curr_charge, card.ability.extra.max_charge}
    local extra_vars = tboj_delirious_effects[form] and tboj_delirious_effects[form].loc_vars(self, info_queue, card, form) or {}
    for _, v in pairs(extra_vars) do
      vars[#vars+1] = v
    end
    if extra_vars.elements then vars.elements = extra_vars.elements end
    return {vars = vars, key = form ~= "delirious" and "active_tboj_delirious_"..form or nil}
  end,
  calculate = function(self, card, context)
    if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint and context.beat_boss then
      TBOJ.charge_active(card, card.ability.extra.max_charge)
    end

    if card.ability.extra.current_form
    and tboj_delirious_effects[card.ability.extra.current_form]
    and tboj_delirious_effects[card.ability.extra.current_form].calculate then
      return tboj_delirious_effects[card.ability.extra.current_form].calculate(self, card, context, card.ability.extra.current_form)
    end
  end,
  can_use = function(self, card, context, form)
    return card.ability.extra.curr_charge >= card.ability.extra.max_charge
  end,
  use = function(self, card, area, copier)
    self:remove_from_deck(card, false)

    local next = card.ability.extra.current_form
    while next == card.ability.extra.current_form do
      next = pseudorandom_element(tboj_delirious_bosses, "tboj_delirious")
    end
    card.ability.extra.current_form = next

    self:set_sprites(card)
    SMODS.calculate_effect({
      message = localize('tboj_delirious_ex'),
    }, card)
    play_sound('tboj_delirium_cry')

    self:add_to_deck(card, false)
  end,
  set_sprites = function(self, card, front)
    if card.ability.extra.current_form and card.ability.extra.current_form ~= "delirious" then
      card.children.floating_sprite:set_sprite_pos(tboj_delirious_effects[card.ability.extra.current_form].soul_pos)
    else
      card.children.floating_sprite:set_sprite_pos({x = 1, y = 0})
    end
  end,
  add_to_deck = function(self, card, from_debuff)
    if card.ability.extra.current_form
    and tboj_delirious_effects[card.ability.extra.current_form]
    and tboj_delirious_effects[card.ability.extra.current_form].add_to_deck then
      tboj_delirious_effects[card.ability.extra.current_form].add_to_deck(self, card, from_debuff, card.ability.extra.current_form)
    end
  end,
  remove_from_deck = function(self, card, from_debuff)
    if card.ability.extra.current_form
    and tboj_delirious_effects[card.ability.extra.current_form]
    and tboj_delirious_effects[card.ability.extra.current_form].remove_from_deck then
      tboj_delirious_effects[card.ability.extra.current_form].remove_from_deck(self, card, from_debuff, card.ability.extra.current_form)
    end
  end,
  keep_on_use = function(self, card, context, form)
    return true
  end,
  in_pool = function(self)
    return TBOJ.in_pool(self)
  end,
  attributes = {"tboj_angel"}
}