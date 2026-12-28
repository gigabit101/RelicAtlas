do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.final_material then
  __relic_atlas_v5.final_material=true
local previous={}
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ADJUST)  e:SetOperation(function()
 if used then return end
 local current={}
 for c in Duel.GetFieldGroup(0,LOCATION_MZONE,0):Iter() do
  if c:IsFaceup() and c:IsType(TYPE_XYZ) then
   local id=c:GetFieldID()
   local now=c:GetOverlayCount()
   current[id]=now
   if previous[id] and previous[id]>0 and now==0 then
    used=true Relic.Flash()
    local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(700) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q)
    break
   end
  end
 end
 previous=current
end) Duel.RegisterEffect(e,0) end
 end
end
