do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.fusion_ransom then
  __relic_atlas_v6.fusion_ransom=true
local used,pending=false,false
local function reward()
 if used or not pending then return end
 pending=false
 if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)<2 then return end
 used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT)
end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS) e:SetOperation(function(e,tp,eg)
 if used or pending or not eg then return end
 for c in eg:Iter() do
  if c:IsSummonPlayer(1) and c:IsSummonType(SUMMON_TYPE_FUSION) then
   local material=c:GetMaterial()
   if material and material:IsExists(function(m) return m:IsOwner(0) and m:IsMonster() end,1,nil) then
    pending=true
    if Duel.GetCurrentChain()==0 then reward() end
    return
   end
  end
 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END) e:SetOperation(function() reward() end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.overlay_insurance then
  __relic_atlas_v6.overlay_insurance=true
local previous={}
local initialized=false
local paid=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ADJUST) e:SetOperation(function()
 local current={}
 local fresh=false
 for p=0,1 do
  for x in Duel.GetFieldGroup(p,LOCATION_MZONE,0):Iter() do
   if x:GetOverlayCount()>0 then
    for c in x:GetOverlayGroup():Iter() do
     local id=c:GetCardID()
     current[id]=true
     if initialized and not previous[id] and p==1 and x:IsFaceup() and x:IsType(TYPE_XYZ) and c:IsOwner(0) and c:GetOriginalType()&TYPE_MONSTER~=0 then fresh=true end
    end
   end
  end
 end
 previous=current
 initialized=true
 if fresh and paid~=Duel.GetTurnCount() then
  paid=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,800,REASON_EFFECT)
 end
end) Duel.RegisterEffect(e,0) end
 end
end
