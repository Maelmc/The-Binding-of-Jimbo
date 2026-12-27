local function reset_tboj_card(key, amount, unique_ranks)
  if not key then return end
  if not amount then amount = 1 end
  for i = 1, amount do
    G.GAME.current_round[key..i] = { rank = 'Ace', id = 14, suit = "Spades" }
  end
  local valid_cards = {}
  for _, playing_card in ipairs(G.playing_cards) do
    if not SMODS.has_no_rank(playing_card) then
      valid_cards[#valid_cards + 1] = playing_card
    end
  end
  pseudoshuffle(valid_cards, key .. G.GAME.round_resets.ante)
  local ranks = {}
  for i = 1, amount do
    local rank_diff = 0
    if unique_ranks and valid_cards[i] then
      while valid_cards[i+rank_diff] and TBOJ.table_contains(ranks, valid_cards[i+rank_diff].base.id) do
        rank_diff = rank_diff + 1
      end
      while (rank_diff > 0) and not valid_cards[i+rank_diff] do
        rank_diff = rank_diff - 1
      end
      ranks[#ranks+1] = valid_cards[i+rank_diff].base.id
    end
    G.GAME.current_round[key..i].rank = valid_cards[i+rank_diff] and valid_cards[i+rank_diff].base.value or "Ace"
    G.GAME.current_round[key..i].id = valid_cards[i+rank_diff] and valid_cards[i+rank_diff].base.id or 14

    G.GAME.current_round[key..i].suit = valid_cards[i] and valid_cards[i].base.suit or "Spades"
  end
end

local function reset_fruity_plum_suit()
  local valid_suits = {}
  for _, v in pairs(SMODS.Suits) do
    if v.key ~= G.GAME.tboj_fruity_plum_suit then valid_suits[#valid_suits + 1] = v end
  end
  if valid_suits[1] then
    local suit = pseudorandom_element(valid_suits, pseudoseed('tboj_fruity_plum'..G.GAME.round_resets.ante))
    G.GAME.tboj_fruity_plum_suit = suit.key
  end
end

local function pick_delirium_bosses()
  local picks = {}
  G.GAME.current_round.tboj_delirium_picks = {}
  for k, _ in pairs(G.GAME.tboj_bosses_defeated) do
    if k ~= "bl_tboj_delirium" then picks[#picks+1] = k end
  end
  pseudoshuffle(picks, "tboj_delirium_picks")
  for i = 1, math.floor(#picks/2) do
    G.GAME.current_round.tboj_delirium_picks[i] = picks[i]
  end
end

SMODS.current_mod.calculate = function(self, context)
  if G.GAME.modifiers.tboj_aprils_fool and context.buying_card and not (context.card.ability.set == "Voucher") then
    print("here")
    local _k = SMODS.poll_object({type = context.card.ability.set, seed = "tboj_aprils_fools" .. G.GAME.round_resets.ante}) --TBOJ.get_random_key({set = context.card.ability.set, seed = "tboj_aprils_fools" .. G.GAME.round_resets.ante})
    local _card = context.card
    TBOJ.reroll(_card, _k, true)
  end

  if G.GAME.modifiers.tboj_aprils_fool and context.using_active then
    local _k = SMODS.poll_object({type = context.active.ability.set, seed = "tboj_aprils_fools" .. G.GAME.round_resets.ante}) --TBOJ.get_random_key({set = context.active.ability.set, seed = "tboj_aprils_fools" .. G.GAME.round_resets.ante})
    local _card = context.active
    TBOJ.reroll(_card, _k, true)
    G.E_MANAGER:add_event(Event({
      func = function()
        if _card.ability.extra.curr_charge then
          _card.ability.extra.curr_charge = 0
        end
        return true
      end
    }))
  end

  -- Change Fruity Plum's suit each hand
  -- Save last hand for Dead Eye
  if context.after then
    reset_fruity_plum_suit()
    TBOJ.save_last_hand(context)
  end

  -- Adjust Planetarium odds
  if G.GAME.tboj_planetarium_rate ~= "fix" then
    if context.ending_shop then
      G.GAME.tboj_planetarium_rate = G.GAME.tboj_planetarium_rate + 0.02
    end

    if context.open_booster then
      G.GAME.tboj_planetarium_rate = G.GAME.tboj_planetarium_rate - 0.01
    end

    if context.skip_blind then
      G.GAME.tboj_planetarium_rate = G.GAME.tboj_planetarium_rate + 0.2
    end
  end

  -- Modify Planetarium weight
  if context.modify_weights then
    local total_w = 0
    local planetarium_pos
    for k, v in pairs(context.pool) do
      if v.key == "p_tboj_planetarium_pack_1" then
        planetarium_pos = k
      else
        total_w = total_w + v.weight
      end
    end
    if planetarium_pos then
      if G.GAME.tboj_planetarium_rate == "fix" or G.GAME.tboj_planetarium_rate < 0.01 then
        context.pool[planetarium_pos].weight = 0.01 * total_w / (1 - 0.01)
      elseif G.GAME.tboj_planetarium_rate >= 1 then
        context.pool[planetarium_pos].weight = 9999999
      else
        context.pool[planetarium_pos].weight = G.GAME.tboj_planetarium_rate * total_w / (1 - G.GAME.tboj_planetarium_rate)
      end
    end
  end

  -- Add defeated boss to defeated boss list for Delirium
  if context.end_of_round and context.beat_boss then
    G.GAME.tboj_bosses_defeated[G.GAME.blind.config.blind.key] = true
  end

  -- Clear some card specific flags at end of round (better to do here than on the card that set the flag in case it cannot for some reason)
  if context.end_of_round and context.game_over == false and context.main_eval then
    for _, v in pairs(G.playing_cards) do
      v.tboj_monstro_lung_target = nil
      v.tboj_seraphim_target = nil
      v.tboj_rubber_cement = nil
      v.tboj_poop_hand = nil
    end
  end
end

function SMODS.current_mod.reset_game_globals(run_start)
  if run_start then
    G.GAME.tboj_bosses_defeated = {}
    G.GAME.tboj_last_full_hand = {}
    G.GAME.tboj_last_scored_hand = {}
    G.GAME.tboj_planetarium_rate = 0.01
    reset_fruity_plum_suit()
  end
  reset_tboj_card("tboj_death_list_card")
  reset_tboj_card("tboj_marked_card", 3, true)
  reset_tboj_card("tboj_eye_of_the_occult_card")
  pick_delirium_bosses()
  reset_tboj_card("tboj_the_wiz_card", 2, true)
end

function SMODS.current_mod.set_debuff(card)
  if next(SMODS.find_card("j_tboj_venus")) then return "prevent_debuff" end
  if card.ability.tboj_monstro then return true end
  return false
end

function SMODS.current_mod.custom_card_areas(game)
  game.tboj_Actives = CardArea(
    0, 0.95*G.CARD_H + 0.3,
    2.3*G.CARD_W * 0.7,
    0.95*G.CARD_H,
    {card_limit = G.GAME.starting_params.tboj_active_slot, type = 'joker', highlight_limit = 1, align_buttons = true}
  )
  game.tboj_Actives.config.align_buttons = true
  game.tboj_Actives.T.x = G.deck.T.x
  game.tboj_Actives.T.y = G.deck.T.y - G.deck.T.h * 2.25


  game.tboj_Trinkets = CardArea(
    0, 0.95*G.CARD_H + 0.3,
    2.3*G.CARD_W * 0.7,
    0.95*G.CARD_H,
    {card_limit = G.GAME.starting_params.tboj_trinket_slot, type = 'joker', highlight_limit = 1, align_buttons = true}
  )
  game.tboj_Trinkets.config.align_buttons = true
  game.tboj_Trinkets.T.x = G.deck.T.x
  game.tboj_Trinkets.T.y = G.deck.T.y - G.deck.T.h * 1.125

  game.tboj_flies = CardArea(
    0, 0.95*G.CARD_H + 0.3,
    4.9*G.CARD_W * 0.3,
    0.1,
    {card_limit = 0, type = 'joker', highlight_limit = 0, bg_colour = G.C.CLEAR, align_buttons = true}
  )
  game.tboj_flies.config.align_buttons = true
  game.tboj_flies.T.x = G.consumeables.T.x - 4.9*G.CARD_W*0.4
  game.tboj_flies.T.y = G.consumeables.T.y + G.consumeables.T.h + 0.35


  game.tboj_spiders = CardArea(
    0, 0.95*G.CARD_H + 0.3,
    4.9*G.CARD_W * 0.3,
    0.1,
    {card_limit = 0, type = 'joker', highlight_limit = 0, bg_colour = G.C.CLEAR, align_buttons = true}
  )
  game.tboj_spiders.config.align_buttons = true
  game.tboj_spiders.T.x = game.tboj_flies.T.x + game.tboj_flies.T.w + 0.1
  game.tboj_spiders.T.y = game.tboj_flies.T.y
end

SMODS.current_mod.config_tab = function()
    return {
      n = G.UIT.ROOT,
      config = {
        align = "cm",
        padding = 0.05,
        colour = G.C.CLEAR,
      },
      nodes = {
        {
          n = G.UIT.R,
          config = {
              align = "cm",
              padding = 0.25,
              colour = G.C.CLEAR,
          },
          nodes = {
            create_toggle({
              label = localize("tboj_no_vanilla_joker"),
              ref_table = TBOJ.config,
              ref_value = "no_vanilla_joker",
            })
          },
        }
      }
    }
end