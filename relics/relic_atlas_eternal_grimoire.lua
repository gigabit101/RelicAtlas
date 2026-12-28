-- Eternal Guard: prevent ONLY the own Eternal Soul's forced leave-field wipe.
do
 if Duel.GetFlagEffect(0,0x52414C06)==0 then
  Duel.RegisterFlagEffect(0,0x52414C06,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=false
  local active=nil
  local function soul(re,tp)
   local c=re and re:GetHandler()
   return c and c:GetOriginalCode()==48680970 and c:IsOriginalType(TYPE_TRAP)
    and c:IsOwner(tp) and c:IsPreviousControler(tp)
    and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP)
    and re:GetCode()==EVENT_LEAVE_FIELD and re:IsHasType(EFFECT_TYPE_TRIGGER_F)
    and re:IsHasCategory(CATEGORY_DESTROY)
  end
  local function eligible(c,tp,re)
   return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsMonster() and c:IsRace(RACE_SPELLCASTER)
    and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_BATTLE|REASON_REPLACE)
    and c:GetReasonPlayer()==tp and c:GetReasonEffect()==re
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EFFECT_DESTROY_REPLACE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   if used or rp~=tp or not soul(re,tp) or not eg:IsExists(eligible,1,nil,tp,re) then return false end
   if chk==0 then return true end
   used=true
   active=re
   Relic.Flash()
   return true
  end)
  e:SetValue(function(e,c)
   return active and eligible(c,e:GetHandlerPlayer(),active)
  end)
  e:SetOperation(function() active=nil end)
  Duel.RegisterEffect(e,0)
 end
end

-- Arcane Relay: a genuine Trap-effect summon of Dark Magician / Girl.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C07)==0 then
  Duel.RegisterFlagEffect(0,0x52414C07,0,0,1)
  local used=-1
  local pending,busy=false,false
  local function original(c)
   if c.GetOriginalCodeRule then
    local k=c:GetOriginalCodeRule()
    if k and k~=0 then return k end
   end
   return c:GetOriginalCode()
  end
  local function named(c)
   local k=original(c)
   return k==46986414 or k==38033121
  end
  local function eligible(c,tp)
   return c:IsOwner(tp) and c:IsFaceup() and c:IsSpellTrap()
      and c:ListsCode(46986414) and c:IsAbleToGrave()
  end
  local function finish(tp)
   if busy or not pending or used==D.GetTurnCount() or D.GetCurrentChain()~=0 then return end
   pending=false
   local g=D.GetMatchingGroup(eligible,tp,LOCATION_REMOVED,0,nil,tp)
   if #g==0 then return end
   busy=true
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
   busy=false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    local handler=reason and reason:GetHandler()
    if c:IsSummonPlayer(tp) and c:IsControler(tp) and named(c) and c:IsMonster()
      and c:GetReasonPlayer()==tp and c:IsSummonType(SUMMON_TYPE_SPECIAL)
      and handler and (handler:GetOriginalType()&TYPE_TRAP)~=0 and reason:IsTrapEffect() then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then finish(tp) end
  end)
  Duel.RegisterEffect(e,0)
  for _,event in ipairs({EVENT_CHAIN_END,EVENT_ADJUST}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(event)
   f:SetOperation(function(e,tp) finish(tp) end)
   Duel.RegisterEffect(f,0)
  end
 end
end
