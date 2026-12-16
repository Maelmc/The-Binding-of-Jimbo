-- Too strong in this state so maybe later
--[[
SMODS.Joker {
  key = "the_wiz",
  pos = {x = 12, y = 23},
  config = {extra = {}},
  loc_vars = function(self, info_queue, card)
    local targets = {G.GAME.current_round.tboj_the_wiz_card1, G.GAME.current_round.tboj_the_wiz_card2}
    table.sort(targets, function(a,b) return a.id > b.id end)
    return { vars = {
      localize((targets[1] or {}).rank or 'Ace', 'ranks'),
      localize((targets[2] or {}).rank or 'King', 'ranks'),
    } }
  end,
  rarity = 2,
  cost = 6,
  atlas = "jokers",
  perishable_compat = true,
  eternal_compat = true,
  blueprint_compat = true,
  calculate = function(self, card, context)
    if context.joker_main and context.scoring_name == "Two Pair" and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
      local count1 = 0
      local count2 = 0
      for _, v in pairs(context.poker_hand) do
        local id = v:get_id()
        if id == G.GAME.current_round.tboj_the_wiz_card1.id then
          count1 = count1 + 1
        elseif id == G.GAME.current_round.tboj_the_wiz_card2.id then
          count2 = count2 +1
        end
      end

      if count1 >= 2 and count2 >= 2 then
        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
        G.E_MANAGER:add_event(Event({
          func = (function()
            SMODS.add_card {
                set = 'Spectral',
                key_append = 'tboj_the_wiz'
            }
            G.GAME.consumeable_buffer = 0
            return true
          end)
        }))

        return {
          message = localize('k_plus_spectral'),
          colour = G.C.SECONDARY_SET.Spectral
        }
      end
    end
  end,
  in_pool = function (self, args)
    return TBOJ.in_pool(self, args)
  end,
  attributes = {"generation", "hand_type", "spectral", "consumable"}
}
]]