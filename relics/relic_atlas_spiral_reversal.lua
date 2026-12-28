-- Spiral Reversal: trigger only on real Odd-Eyes Pendulum Dragon doubled battle damage.
do
 if Duel.GetFlagEffect(0,0x52415007)==0 then
  Duel.RegisterFlagEffect(0,0x52415007,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending=nil
  local function eligible(c,tp)
   return c:IsFaceup() and c:IsLocation(LOCATION_EXTRA) and c:IsOwner(tp)
    and c:IsMonster() and c:IsType(TYPE_PENDULUM)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) and c:IsAbleToHand()
  end
  local function nativeDouble(c,opponent)
   if (c:GetOriginalCode()~=16178681 and c:GetOriginalCodeRule()~=16178681) or c:IsDisabled() then return false end
   for _,e in ipairs({c:IsHasEffect(EFFECT_CHANGE_BATTLE_DAMAGE)}) do
    if e:GetOwner()==c and e:GetHandler()==c and e:IsHasType(EFFECT_TYPE_SINGLE) then
     local condition,value=e:GetCondition(),e:GetValue()
     if type(condition)=="function" and type(value)=="function" then
      local ok,active=pcall(condition,e)
      local vok,multiplier=pcall(value,e,opponent)
      if ok and active and vok and multiplier==DOUBLE_DAMAGE then return true end
     end
    end
   end
   return false
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_PRE_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
   pending=nil
   local opponent=1-tp
   if used==D.GetTurnCount() or ep~=opponent or ev<=0 then return end
   local a,b=D.GetAttacker(),D.GetAttackTarget()
   if not a or not b or not a:IsFaceup() or not b:IsFaceup() then return end
   local c,other=a,b
   if not a:IsControler(tp) then c,other=b,a end
   if not c:IsControler(tp) or not other:IsControler(1-tp) or not nativeDouble(c,ep) then return end
   local base=math.abs(a:GetAttack()-(b:IsDefensePos() and b:GetDefense() or b:GetAttack()))
   if base>0 and ev==2*base then pending={card=c,damage=ev,opponent=ep} end
  end)
  register(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
   local p=pending
   pending=nil
   if not p or not eg:IsContains(p.card) or ep~=p.opponent or ev~=p.damage or used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(eligible,tp,LOCATION_EXTRA,0,nil,tp)
   if #g==0 then return end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then return end
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and eligible(c,tp) and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
  end)
  register(EVENT_DAMAGE_STEP_END,function() pending=nil end)
 end
end
