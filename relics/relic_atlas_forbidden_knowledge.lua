-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415304
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used,pending=false,false
local function reward(p)
 if not pending then return end pending=false
 if used or D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 or not D.IsPlayerCanDraw(p,1) then return end
 used=true Relic.Flash() D.Draw(p,1,REASON_EFFECT)
end
reg(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
 if used or ep~=tp or rp~=tp or not re or #eg==0 or not re:IsHasType(EFFECT_TYPE_IGNITION) then return end
 local h=re:GetHandler()
 if not h or h:GetOriginalCodeRule()~=70791313 or not h:IsOwner(tp) then return end
 pending=true
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
