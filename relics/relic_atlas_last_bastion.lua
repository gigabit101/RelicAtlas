do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.unbreakable_seal then
  __relic_atlas_v5.unbreakable_seal=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=1 or not re then return end
 local ok,g,n,pl,pos=Duel.GetOperationInfo(ev,CATEGORY_POSITION)
 if not ok or not g or not pos or pos&POS_FACEDOWN==0 then return end
 local c=g:Filter(function(c) return c:IsControler(0) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsCanTurnSet() end,nil):GetFirst()
 if not c then return end
 used=true Relic.Flash()
 local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_CANNOT_TURN_SET) q:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CHAIN)
 c:RegisterEffect(q)
 local cleanup=Effect.GlobalEffect() cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) cleanup:SetCode(EVENT_CHAIN_SOLVED)
 cleanup:SetOperation(function(z,_,_,_,link) if link==ev then q:Reset() z:Reset() end end) cleanup:SetReset(RESET_CHAIN) Duel.RegisterEffect(cleanup,0)
end) Duel.RegisterEffect(e,0) end
 end
end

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
