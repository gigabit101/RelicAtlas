do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.mutual_ruin then
    __relic_atlas_v1.mutual_ruin=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DESTROYED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if last==Duel.GetTurnCount() then return end
 local a,b=false,false
 for c in eg:Iter() do
  if c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT) then
   if c:IsPreviousControler(0) then a=true elseif c:IsPreviousControler(1) then b=true end
  end
 end
 if a and b then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,500,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.backrow_audit then
    __relic_atlas_v1.backrow_audit=true
local used=false
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=1 then return end
 local a,b=0,0
 for i=0,4 do
  local c=Duel.GetFieldCard(0,LOCATION_SZONE,i) local d=Duel.GetFieldCard(1,LOCATION_SZONE,i)
  if c and c:IsFacedown() then a=a+1 end
  if d and d:IsFacedown() then b=b+1 end
 end
 if a==0 and b>=4 then if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end end
end) Duel.RegisterEffect(e,0)
  end
end
