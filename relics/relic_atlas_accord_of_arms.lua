do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.stalemate_breaker then
  __relic_atlas_v6.stalemate_breaker=true
local used=false
local a,b,battled,damaged=nil,nil,false,false
local function clear() a,b,battled,damaged=nil,nil,false,false end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ATTACK_ANNOUNCE) e:SetOperation(function()
 clear()
 if used then return end
 local x,y=Duel.GetAttacker(),Duel.GetAttackTarget()
 if x and y and x:IsControler(0) and y:IsControler(1) then a,b=x,y end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ATTACK_DISABLED) e:SetOperation(function() clear() end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_BATTLE_DAMAGE) e:SetOperation(function(e,tp,eg,ep,ev) if a and b and ev>0 then damaged=true end end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_BATTLED) e:SetOperation(function() if a and b and Duel.GetAttacker()==a and Duel.GetAttackTarget()==b then battled=true end end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DAMAGE_STEP_END) e:SetOperation(function()
 if not used and battled and not damaged and a and b and a:IsFaceup() and a:IsControler(0) and b:IsControler(1) and a:IsLocation(LOCATION_MZONE) and b:IsLocation(LOCATION_MZONE) then
  used=true Relic.Flash()
  local q=Effect.CreateEffect(a) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(500) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) a:RegisterEffect(q)
 end
 clear()
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.arcane_accord then
  __relic_atlas_v6.arcane_accord=true
local used=false
local types=0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING) e:SetOperation(function(e,tp,eg,ep,ev,re)
 if used or not re then return end
 if ev==1 then types=0 end
 if re:IsMonsterEffect() then types=types|1
 elseif re:IsSpellEffect() then types=types|2
 elseif re:IsTrapEffect() then types=types|4 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END) e:SetOperation(function()
 local mask=types types=0
 if not used and mask==7 then used=true Relic.Flash() Duel.Recover(0,1000,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
