SMODS.Seal {
  key = 'white',
  atlas = "tboj_stickers",
  pos = { x = 1, y = 0 },
  config = { extra = { } },
  loc_vars = function(self, info_queue, card)
  end,
  badge_colour = G.C.JOKER_GREY,
  calculate = function(self, card, context)
    if context.main_scoring and context.cardarea == "unscored" and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
      G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
      
      return {
        message = localize('tboj_plus_loot'),
        colour = G.C.TBOJ.LOOT,
        func = function()
          G.E_MANAGER:add_event(Event({
            trigger = 'after',
            func = function()
              G.GAME.consumeable_buffer = 0
              play_sound('timpani')
              SMODS.add_card({ set = "tboj_Loot", key_append = "tboj_white_seal" })
              return true
            end
          }))
        end
      }
    end
  end,
}