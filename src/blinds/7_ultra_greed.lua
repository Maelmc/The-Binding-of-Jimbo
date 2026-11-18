SMODS.Blind {
  key = "ultra_greed",
  dollars = 8,
  mult = 2,
  boss = { showdown = true },
  boss_colour = HEX("DFCB00"),
  pos = { x = 0, y = 26 },
  atlas = "boss_blinds",
  discovered = false,
  debuff = { },
  config = {amount = 5},
  collection_loc_vars = function (self)
    return {vars = {self.config.amount}}
  end,
  loc_vars = function (self)
    return { vars = {self.config.amount}}
  end,
  calculate = function(self, blind, context)
    if not blind.disabled then
      if context.press_play or (context.pre_discard and not context.hook) then
        G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) - blind.effect.amount
        G.E_MANAGER:add_event(Event({
          func = function()
            G.GAME.dollar_buffer = 0
            return true
          end
        }))
        if (G.GAME.dollars + G.GAME.dollar_buffer) < 0 then
          local targets = {}
          for _, v in pairs(G.jokers.cards) do
            if not SMODS.is_eternal(v, blind) then targets[#targets+1] = v end
          end
          if #targets > 0 then
            local target = pseudorandom_element(targets, "tboj_ultra_greed")
            SMODS.destroy_cards(target)
          end
        end
        return {
          dollars = -blind.effect.amount
        }
      end
    end
  end,
  tboj_artist = "Maelmc"
}