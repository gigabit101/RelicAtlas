-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415305
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local defender,field=nil,nil
reg(EVENT_BATTLED,function(e,tp)
 defender,field=nil,nil
 if used==D.GetTurnCount() then return end
 local a,t=D.GetAttacker(),D.GetAttackTarget()
 if a and t and a:IsControler(1-tp) and t:IsControler(tp) and t:IsOwner(tp) and t:GetOriginalCodeRule()==13039848 then
  defender=t field=t:GetFieldID()
 end
end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local c,id=defender,field defender,field=nil,nil
 if used==D.GetTurnCount() or not c or c:GetFieldID()~=id or not c:IsLocation(LOCATION_MZONE)
  or not c:IsControler(tp) or c:IsStatus(STATUS_BATTLE_DESTROYED) then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(tp,600,REASON_EFFECT)
end)
 end
end
