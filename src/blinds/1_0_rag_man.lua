SMODS.Blind {
  key = "rag_man",
  dollars = 5,
  mult = 2,
  boss = { showdown = false, min = 1, max = 80 },
  boss_colour = HEX("D2CCA3"),
  pos = { x = 0, y = 27 },
  atlas = "boss_blinds",
  discovered = false,
  debuff = { },
  config = {},
  collection_loc_vars = function (self)
    return {vars = {}}
  end,
  loc_vars = function (self)
    return {vars = {}}
  end,
  calculate = function(self, blind, context)
    if context.before then
      local raglings = {}
      for i = 1, #context.full_hand - #context.scoring_hand do
        local ragling = SMODS.create_card {
          set = "tboj_spiderfly",
          key = "spiderfly_tboj_ragling",
          area = G.tboj_spiders
        }
        raglings[#raglings+1] = ragling
        ragling.states.visible = nil
        ragling:add_to_deck()
        G.tboj_spiders:emplace(ragling)
      end

      return {
        func = function()
          if #raglings > 0 then
            SMODS.calculate_effect({message = localize('tboj_spiders_ex'), colour = G.C.RED}, blind)
          end
          for _, v in ipairs(raglings) do
            G.E_MANAGER:add_event(Event({
              func = function()
                v:start_materialize()
                return true
              end
            }))
          end
        end
      }
    end
  end,
  defeat = function(self)
  end,
  disable = function(self)
    self.config.disabled = true
  end,
  tboj_artist = "Maelmc"
}