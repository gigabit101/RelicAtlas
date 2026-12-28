do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415002
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local flag=0x52415052
  local function eligible(c,p)
   return c:IsControler(1-p) and c:IsLocation(LOCATION_SZONE|LOCATION_FZONE)
    and c:IsFacedown() and c:IsSpellTrap()
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_BATTLE_DAMAGE)
  e:SetOperation(function(e,tp,eg,ep,ev)
   local turn=D.GetTurnCount()
   if used==turn or ep~=(1-tp) or ev<=0 or D.GetAttackTarget()~=nil then return end
   local a=D.GetAttacker()
   if not a or not eg or not eg:IsContains(a) or not a:IsControler(tp) or not a:IsType(TYPE_TOON) then return end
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

-- Relic Atlas: Animated Arsenal.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415004)==0 then
  Duel.RegisterFlagEffect(0,0x52415004,0,0,1)
  local function toon(c,p)
   return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsMonster()
    and c:IsOwner(p) and c:IsControler(p) and (c:GetOriginalType()&TYPE_TOON)~=0
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return toon(c,c:GetControler())
  end)
  e:SetValue(function(e,c)
   local p=c:GetControler()
   local own=c:GetOriginalCodeRule()
   local names={}
   local count=0
   for other in D.GetFieldGroup(p,LOCATION_MZONE,0):Iter() do
    if other~=c and toon(other,p) then
     local name=other:GetOriginalCodeRule()
     if name and name>0 and name~=own and not names[name] then
      names[name]=true
      count=count+1
     end
    end
   end
   return math.min(count,4)*200
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Relic Atlas: Living Storybook (fusion-exclusive bonus).
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415009)==0 then
  Duel.RegisterFlagEffect(0,0x52415009,0,0,1)
  local used=false
  local pending=nil
  local function toon(c,p)
   return c and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(p)
     and c:IsMonster() and (c:IsType(TYPE_TOON) or c:IsSetCard(0x62))
  end
  local function externalExtra(c,our)
   -- The engine's monster-only extra attack is unusable after a direct hit.
   -- Do not override or combine existing additional-attack permissions.
   if c:IsHasEffect(EFFECT_EXTRA_ATTACK_MONSTER) or c:IsHasEffect(EFFECT_ATTACK_ALL) then return true end
   for _,e in ipairs({c:IsHasEffect(EFFECT_EXTRA_ATTACK)}) do
    if e~=our then return true end
   end
   return false
  end
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev,re,r,rp)
   local opponent=1-tp
   if used or pending or ep~=opponent or ev<=0 or D.GetTurnPlayer()~=tp then return end
   local c=D.GetAttacker()
   if not toon(c,tp) or D.GetAttackTarget() or not eg or not eg:IsContains(c)
      or c:GetAttackAnnouncedCount()~=1 or externalExtra(c,nil) then return end
   pending={card=c,field=c:GetFieldID(),turn=D.GetTurnCount()}
  end)
  register(EVENT_DAMAGE_STEP_END,function(e,tp)
   local claim=pending
   pending=nil
   if used or not claim or claim.turn~=D.GetTurnCount() or D.GetTurnPlayer()~=tp then return end
   local c=claim.card
   if not toon(c,tp) or c:GetFieldID()~=claim.field or D.GetAttacker()~=c
      or c:GetAttackAnnouncedCount()~=1 or externalExtra(c,nil)
      or c:IsHasEffect(EFFECT_CANNOT_ATTACK) or c:IsHasEffect(EFFECT_CANNOT_ATTACK_ANNOUNCE)
      or D.IsPlayerAffectedByEffect(tp,EFFECT_SKIP_BP) then return end
   if not D.IsExistingMatchingCard(function(m) return m:IsCanBeBattleTarget(c) end,tp,0,LOCATION_MZONE,1,nil) then return end

   -- One general slot is needed by this native core after a direct attack.
   -- Pair it with a native no-direct restriction; the slot has no value without
   -- that exact restriction being active. Existing native attacks/costs remain.
   local extra=Effect.CreateEffect(c)
   local lock=Effect.CreateEffect(c)
   local conflicted=false
   local reset=RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_PHASE|PHASE_BATTLE|PHASE_END
   local function compatible()
    if conflicted or not toon(c,tp) then return false end
    if externalExtra(c,extra) then conflicted=true return false end
    return true
   end
   local function active(code,wanted)
    for _,e in ipairs({c:IsHasEffect(code)}) do if e==wanted then return true end end
    return false
   end
   extra:SetType(EFFECT_TYPE_SINGLE)
   extra:SetCode(EFFECT_EXTRA_ATTACK)
   extra:SetValue(function()
    return compatible() and active(EFFECT_CANNOT_DIRECT_ATTACK,lock) and 1 or 0
   end)
   extra:SetReset(reset)
   lock:SetType(EFFECT_TYPE_SINGLE)
   lock:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
   lock:SetCondition(function()
    return compatible() and active(EFFECT_EXTRA_ATTACK,extra)
   end)
   lock:SetReset(reset)
   c:RegisterEffect(extra)
   c:RegisterEffect(lock)
   used=true
   Relic.Flash()
  end)
  register(EVENT_PHASE_START+PHASE_MAIN2,function() pending=nil end)
  register(EVENT_PHASE_START+PHASE_END,function() pending=nil end)
 end
end
