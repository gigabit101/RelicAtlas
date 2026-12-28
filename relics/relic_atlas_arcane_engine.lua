do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.pendulum_echo then
  __relic_atlas_v5.pendulum_echo=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS)  e:SetOperation(function(e,tp,eg)
 if used or not eg  then return end
 for c in eg:Iter() do
  if c:IsControler(0) and c:IsSummonPlayer(0) and c:IsSummonType(SUMMON_TYPE_PENDULUM) then
   if not used then used=true Relic.Flash() end
   local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(400) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q)
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.counter_battery then
  __relic_atlas_v5.counter_battery=true
local previous={}
local turn=-1
local paid=0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ADJUST)  e:SetOperation(function()
 if turn~=Duel.GetTurnCount() then turn=Duel.GetTurnCount() paid=0 end
 local current={}
 local lost=0
 for c in Duel.GetFieldGroup(0,LOCATION_ONFIELD,0):Iter() do
  if c:IsFaceup() and c.GetAllCounters then
   local id=c:GetFieldID()
   local now=c:GetAllCounters()
   local old=previous[id]
   if old then for kind,n in pairs(old) do lost=lost+math.max(0,n-(now[kind] or 0)) end end
   current[id]=now
  end
 end
 previous=current
 local gain=math.min(800-paid,200*lost)
 if gain>0 then paid=paid+gain Relic.Flash() Duel.Recover(0,gain,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
