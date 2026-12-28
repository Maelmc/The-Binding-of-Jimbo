-- White Pony
SMODS.Consumable {
  key = "white_pony",
  set = "Spectral",
  pos = { x = 3, y = 2 },
  atlas = "consumables",
  cost = 4,
  unlocked = true,
  config = {extra = {select = 1}},
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = G.P_SEALS.tboj_white
    return {vars = {card.ability.extra.select}}
  end,
  can_use = function(self, card)
    return G.hand and #G.hand.highlighted == card.ability.extra.select
  end,
  use = function(self, card, area, copier)
    for _, v in ipairs(G.hand.highlighted) do
      G.E_MANAGER:add_event(Event({
          func = function()
              play_sound('tarot1')
              card:juice_up(0.3, 0.5)
              return true
          end
      }))

      G.E_MANAGER:add_event(Event({
          trigger = 'after',
          delay = 0.1,
          func = function()
              v:set_seal("tboj_white", nil, true)
              return true
          end
      }))
    end

    delay(0.5)
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.2,
        func = function()
            G.hand:unhighlight_all()
            return true
        end
    }))
  end,
  attributes = {"modify_card", "seals"},
}

-- Smelter
SMODS.Consumable {
  key = "smelter",
  set = "Spectral",
  pos = { x = 12, y = 0 },
  atlas = "consumables",
  cost = 4,
  unlocked = true,
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = {set = 'Other', key = 'tboj_negative_trinket', vars = {1}}
    return {vars = {}}
  end,
  can_use = function(self, card)
    return G.tboj_Trinkets and #G.tboj_Trinkets.highlighted == 1
  end,
  use = function(self, card, area, copier)
    G.E_MANAGER:add_event(Event({
      func = function()
        local target = G.tboj_Trinkets.highlighted[1]
        target:set_edition("e_negative",true)
        return true
      end
    }))
  end,
  attributes = {"editions"},
  tboj_artist = "Okronix"
}

local get_prev_joker = function(key)
  for k, v in ipairs(G.P_CENTER_POOLS.Joker) do
    if v.key == key then
      for l = k-1, 1, -1 do
        local prev = G.P_CENTER_POOLS.Joker[l]
        if (not SMODS.hide_from_collection(prev)) and (prev.rarity ~= "tboj_transformation") and (prev.rarity ~= "tboj_the_beast") then
          return prev.key
        end
      end
      return -- only if somehow there's no previous joker? more of a failsafe than anything
    end
  end
end

-- Spindown Dice
SMODS.Consumable {
  key = "spindown_dice",
  set = "Spectral",
  pos = { x = 0, y = 0 },
  atlas = "consumables",
  cost = 4,
  unlocked = true,
  loc_vars = function(self, info_queue, card)
    info_queue[#info_queue+1] = {set = 'Other', key = 'tboj_reroll'}
    local name = ""
    local prevname = ""
    local reroll_into = ""
    local target = TBOJ.leftmost_or_selected_joker()
    if not target then
      reroll_into = localize("tboj_no_target")
    else
      name = localize({type = 'name_text', key = target.config.center.key, set = "Joker"})
      if not TBOJ.can_reroll(target) then
        reroll_into = localize("tboj_cannot_reroll")
      elseif target.config.center.key == "j_joker" or target.config.center.key == "j_tboj_the_sad_onion" then
        reroll_into = localize("tboj_will_be_destroyed")
      else
        local prevkey = get_prev_joker(target.config.center.key)
        if not prevkey then
          reroll_into = localize("tboj_cannot_reroll")
        else
          reroll_into = localize("tboj_will_reroll_into")
          prevname = localize({type = 'name_text', key = prevkey, set = "Joker"})
        end
      end
    end
    return {vars = {name, reroll_into, prevname}}
  end,
  can_use = function(self, card)
    local target = TBOJ.leftmost_or_selected_joker()
    return target and target.config and target.config.center and target.config.center.key and TBOJ.can_reroll(target)
  end,
  use = function(self, card, area, copier)
    local target = TBOJ.leftmost_or_selected_joker()
    if not TBOJ.can_reroll(target) then return end
    if target.config.center.key == "j_joker" or target.config.center.key == "j_tboj_the_sad_onion" then
      G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.4,
        func = function()
          SMODS.destroy_cards(target,{bypass_eternal = true})
          return true
        end
      }))
      return
    end
    local prevkey = get_prev_joker(target.config.center.key)
    if prevkey then
      G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.4,
        func = function()
          TBOJ.reroll(target, prevkey)
          return true
        end
      }))
    end
  end
}