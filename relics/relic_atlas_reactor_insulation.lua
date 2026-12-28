-- Relic Atlas: Reactor Insulation.
do
 if Duel.GetFlagEffect(0,0x52414B01)==0 then
  Duel.RegisterFlagEffect(0,0x52414B01,0,0,1)
  local used=false
  local pending=nil
  local function delayed(re,r)
   if (r&REASON_EFFECT)==0 or not re then return false end
   local h=re:GetHandler()
   if not h or h:GetOriginalCode()~=37630732 or re:GetCode()~=EVENT_PHASE+PHASE_END then return false end
   -- Verify Power Bond's own delayed damage operation, not another copied effect.
   local script=_G["c37630732"]
   return script and script.damop and re:GetOperation()==script.damop
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_CHANGE_DAMAGE)
  e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  e:SetTargetRange(1,0)
  e:SetValue(function(e,re,val,r,rp)
   if used or val<=0 or not delayed(re,r) then return val end
   local reduced=math.floor(val/2)
   if reduced==0 then
    -- Our own reduction prevented the entire 1 LP hit, so no damage event will follow.
    used=true
    pending=nil
    Relic.Flash()
   else
    -- Commit when native damage occurs. Another modifier may still prevent the hit.
    pending=re
   end
   return reduced
  end)
  Duel.RegisterEffect(e,0)
  local done=Effect.GlobalEffect()
  done:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  done:SetCode(EVENT_DAMAGE)
  done:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not used and ep==tp and ev>0 and pending and re==pending and delayed(re,r) then
    pending=nil
    used=true
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(done,0)
 end
end
