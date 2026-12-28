do
 local guard=0x52414805
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function eligible(c)
   return c:IsCode(63035430,47596607) and c:IsAbleToHand()
  end
  local function add()
   local g=Duel.GetMatchingGroup(eligible,0,LOCATION_DECK,0,nil)
   if #g==0 then return end
   local chosen=g:GetFirst()
   if #g>1 and g:IsExists(function(c) return not c:IsCode(chosen:GetCode()) end,1,nil) then
    Relic.Show()
    Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATOHAND)
    chosen=g:Select(0,1,1,nil):GetFirst()
   end
   local send=Duel.SendtoHand
   if chosen and send(chosen,nil,REASON_EFFECT)>0 then
    Relic.Flash()
    Duel.ConfirmCards(1,chosen)
   end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_STARTUP)
  e:SetOperation(function(e)
   e:Reset()
   -- Match native starting-hand relics: expose each Tag seat's deck, then
   -- restore the initial active seat before the duel proceeds.
   local n=Duel.GetPlayersCount and Duel.GetPlayersCount(0) or 1
   if n>1 and not Duel.TagSwap then return end
   for i=1,n do
    add()
    if n>1 then Duel.TagSwap(0) end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end

do
 local guard=0x52414806
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local function hero(c)
   return c:IsFaceup() and c:IsMonster() and c:IsSetCard(0x3008) and c:IsControler(0)
  end
  local function fusion(c) return hero(c) and c:IsType(TYPE_FUSION) end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_ATTACK_ANNOUNCE)
  e:SetOperation(function(e)
   local turn=Duel.GetTurnCount()
   if used==turn then return end
   local a,t=Duel.GetAttacker(),Duel.GetAttackTarget()
   if not a or not a:IsControler(1) or not t or not hero(t) or t:IsType(TYPE_FUSION)
     or a:IsImmuneToEffect(e) then return end
   local attackable=a:GetAttackableTarget()
   if not attackable then return end
   local g=attackable:Filter(fusion,t)
   if #g==0 then return end
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATTACKTARGET)
   local c=g:Select(0,0,1,nil):GetFirst()
   if not c or not fusion(c) then return end
   local current=Duel.GetAttacker()
   if current~=a or Duel.GetAttackTarget()~=t or not a:GetAttackableTarget():IsContains(c) then return end
   Duel.ChangeAttackTarget(c)
   if Duel.GetAttackTarget()==c then used=turn Relic.Flash() end
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Exclusive Guardian of Hero City bonus.
do
 local guard=0x52414B0D
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=false
  local protectedEffect,protectedLink=nil,nil
  local function city(tp)
   local c=D.GetFieldCard(tp,LOCATION_FZONE,0)
   return c and c:IsFaceup() and c:IsCode(63035430,47596607) and not c:IsDisabled()
  end
  local function eligible(c,tp,re)
   return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsMonster() and c:IsSetCard(0x3008)
    and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE|REASON_BATTLE)
    and c:GetReasonPlayer()==1-tp and c:GetReasonEffect()==re
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EFFECT_DESTROY_REPLACE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   local opponent=1-tp
   if not re or rp~=opponent then return false end
   local same=protectedEffect==re and protectedLink==D.GetCurrentChain()
   if not same and (used or not city(tp)) then return false end
   if not eg:IsExists(eligible,1,nil,tp,re) then return false end
   if chk==0 then return true end
   if not used then
    used=true
    protectedEffect,protectedLink=re,D.GetCurrentChain()
    Relic.Flash()
   end
   return true
  end)
  e:SetValue(function(e,c)
   return protectedEffect and eligible(c,e:GetHandlerPlayer(),protectedEffect)
  end)
  e:SetOperation(function()
   if protectedLink==0 then protectedEffect,protectedLink=nil,nil end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function()
   protectedEffect,protectedLink=nil,nil
  end)
  Duel.RegisterEffect(f,0)
  local done=Effect.GlobalEffect()
  done:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  done:SetCode(EVENT_CHAIN_SOLVED)
  done:SetOperation(function(e,tp,eg,ep,ev,re)
   if protectedEffect==re then protectedEffect,protectedLink=nil,nil end
  end)
  Duel.RegisterEffect(done,0)
 end
end
