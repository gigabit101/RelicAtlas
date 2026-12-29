-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415608
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local recover=false
reg(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
 if used==D.GetTurnCount() or ep~=(1-tp) or ev<=0 or D.GetAttackTarget()~=nil or not D.IsEnvironment(22702055) then return end
 local c=D.GetAttacker()
 if not c or not c:IsOwner(tp) or not c:IsControler(tp) or c:GetOriginalCodeRule()~=64342551 or not eg:IsContains(c) then return end
 used=D.GetTurnCount() Relic.Flash() D.Damage(1-tp,400,REASON_EFFECT)
 if D.GetFlagEffect(tp,0x5241560c)>0 and D.GetFlagEffect(tp,0x5241561c)==0 then recover=true end
end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local ok=recover recover=false if not ok then return end
 local g=D.GetMatchingGroup(function(c) return c:IsOwner(tp) and c:GetOriginalCodeRule()==18605135 and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() if not D.SelectYesNo(tp,94) then return end
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.RegisterFlagEffect(tp,0x5241561c,0,0,1) Relic.Flash() D.ConfirmCards(1-tp,c) end
end)
 end
end
