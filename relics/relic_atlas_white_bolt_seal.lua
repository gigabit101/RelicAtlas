do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414C04
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local flag=0x52414C54
  local function eligible(c,p)
   return c:IsControler(1-p) and c:IsLocation(LOCATION_SZONE|LOCATION_FZONE)
    and c:IsFacedown() and c:IsSpellTrap()
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_BATTLE_DAMAGE)
  e:SetOperation(function(e,tp,eg,ep,ev)
   local turn=D.GetTurnCount()
   if used==turn or ep~=(1-tp) or ev<=0 then return end
   local a,t=D.GetAttacker(),D.GetAttackTarget()
   local source=a and a:IsControler(tp) and a or t
   -- Printed Blue-Eyes White Dragon, including its alternate art IDs, not alternative names.
   if not source or not source:IsControler(tp) or source:GetOriginalCodeRule()~=89631139 then return end
   local g=D.GetMatchingGroup(eligible,tp,0,LOCATION_SZONE|LOCATION_FZONE,nil,tp)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
   local c=g:Select(tp,0,1,nil):GetFirst()
   if not c or not eligible(c,tp) then return end
   used=turn
   c:RegisterFlagEffect(flag,RESET_EVENT|(RESETS_STANDARD&~RESET_TURN_SET)|RESET_PHASE|PHASE_END,EFFECT_FLAG_SET_AVAILABLE,1)
   Relic.Flash()
  end)
  Duel.RegisterEffect(e,0)
  local lock=Effect.GlobalEffect()
  lock:SetType(EFFECT_TYPE_FIELD)
  lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  lock:SetCode(EFFECT_CANNOT_ACTIVATE)
  lock:SetTargetRange(0,1)
  lock:SetValue(function(e,re)
   local c=re and re:GetHandler()
   return c and c:IsLocation(LOCATION_SZONE|LOCATION_FZONE)
    and c:GetFlagEffect(flag)>0 and re:IsHasType(EFFECT_TYPE_ACTIVATE)
  end)
  Duel.RegisterEffect(lock,0)
 end
end
