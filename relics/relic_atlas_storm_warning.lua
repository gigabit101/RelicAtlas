-- Storm Warning: prevent one chosen Harpie's actual opposing card-effect destruction.
do
 if Duel.GetFlagEffect(0,0x52414F08)==0 then
  Duel.RegisterFlagEffect(0,0x52414F08,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=false
  local chosen,source=nil,nil
  local declined,declinedLink=nil,nil
  local function eligible(c,tp,re)
   return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
    and c:IsMonster() and c:IsSetCard(0x64)
    and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_BATTLE|REASON_REPLACE)
    and c:GetReasonPlayer()==1-tp and c:GetReasonEffect()==re
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EFFECT_DESTROY_REPLACE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   local opponent=1-tp
   if used or not re or rp~=opponent or (declined==re and declinedLink==D.GetCurrentChain())
     or not eg:IsExists(eligible,1,nil,tp,re) then return false end
   if chk==0 then return true end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then
    if D.GetCurrentChain()>0 then declined,declinedLink=re,D.GetCurrentChain() end
    return false
   end
   local g=eg:Filter(eligible,nil,tp,re)
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if not c or not eligible(c,tp,re) then return false end
   chosen,source=c,re
   return true
  end)
  e:SetValue(function(e,c)
   return chosen==c and eligible(c,e:GetHandlerPlayer(),source)
  end)
  e:SetOperation(function()
   if chosen then
    used=true
    Relic.Flash()
    chosen,source=nil,nil
   end
  end)
  Duel.RegisterEffect(e,0)
  local function clear()
   declined,declinedLink=nil,nil
  end
  for _,code in ipairs({EVENT_CHAIN_SOLVED,EVENT_CHAIN_END}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(code)
   f:SetOperation(clear)
   Duel.RegisterEffect(f,0)
  end
 end
end
