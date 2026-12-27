do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.ritual_surplus then
  __relic_atlas_v2.ritual_surplus=true
local turn,total=-1,0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS)  e:SetOperation(function(e,tp,eg)
 if turn~=Duel.GetTurnCount() then turn,total=Duel.GetTurnCount(),0 end
 if total>=800 then return end
 local gain=0
 for c in eg:Iter() do
  if c:IsControler(0) and c:IsSummonType(SUMMON_TYPE_RITUAL) then
   local levels=0
   for mc in c:GetMaterial():Iter() do
    if mc:IsReason(REASON_RELEASE) then levels=levels+math.max(0,mc:GetOriginalLevel()) end
   end
   gain=gain+math.max(0,levels-c:GetOriginalLevel())*200
  end
 end
 gain=math.min(gain,800-total)
 if gain>0 then total=total+gain Relic.Flash() Duel.Recover(0,gain,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
