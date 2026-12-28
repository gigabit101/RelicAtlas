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

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414B03
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local family={[74157028]=true,[1546123]=true,[82315403]=true,[30275298]=true,[30275299]=true,
    [64599569]=true,[79229522]=true,[84058253]=true,[87116928]=true}
  local used=-1
  local pending=nil
  local resolving=nil
  local resolvingPlayer=nil
  local function fusion(c,p)
   return c and c:IsFaceup() and c:IsControler(p) and c:IsLocation(LOCATION_MZONE)
    and c:IsType(TYPE_FUSION) and (c:IsSetCard(0x1093) or family[c:GetOriginalCode()])
  end
  local function extra(c,code,skip)
   local n=0
   for _,e in ipairs({c:IsHasEffect(code)}) do
    if e~=skip then
    local v=e:GetValue()
    if type(v)=="function" then
     local ok,result=pcall(v,e,c)
     if not ok or type(result)~="number" then return nil end
     v=result
    end
    if type(v)~="number" then return nil end
    n=math.max(n,v)
    end
   end
   return n
  end
  local function grant(c,code,value)
   local e=Effect.CreateEffect(c)
   e:SetType(EFFECT_TYPE_SINGLE)
   e:SetCode(code)
   e:SetValue(value)
   e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE|PHASE_END)
   c:RegisterEffect(e)
  end
  local function reward(p)
   if used==D.GetTurnCount() or not pending then return end
   local record=pending
   pending=nil
   local c=record.card
   if not fusion(c,p) or c:GetFieldID()~=record.field or D.GetTurnPlayer()~=p then return end
   -- Match native Double or Nothing's extra-attack primitive, without its ATK boost.
   -- Preserve active general and monster-only attack counts; never override attack restrictions.
   local general=extra(c,EFFECT_EXTRA_ATTACK)
   local monsters=extra(c,EFFECT_EXTRA_ATTACK_MONSTER)
   if general==nil or monsters==nil then return end
   local announced=c:GetAttackAnnouncedCount()
   if announced<1 then return end
   grant(c,EFFECT_EXTRA_ATTACK,function(e)
    local n=extra(c,EFFECT_EXTRA_ATTACK,e)
    return math.max((n or 0)+1,announced)
   end)
   if monsters>0 then
    grant(c,EFFECT_EXTRA_ATTACK_MONSTER,function(e)
     local n=extra(c,EFFECT_EXTRA_ATTACK_MONSTER,e)
     return n and n>0 and n+1 or 0
    end)
   end
   used=D.GetTurnCount()
   Relic.Flash()
  end
  local solve=Effect.GlobalEffect()
  solve:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  solve:SetCode(EVENT_CHAIN_SOLVING)
  solve:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   resolving=re
   resolvingPlayer=rp
  end)
  Duel.RegisterEffect(solve,0)
  local solved=Effect.GlobalEffect()
  solved:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  solved:SetCode(EVENT_CHAIN_SOLVED)
  solved:SetOperation(function()
   resolving=nil resolvingPlayer=nil
  end)
  Duel.RegisterEffect(solved,0)
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_ATTACK_DISABLED)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or pending or D.GetTurnPlayer()~=tp or not re or rp~=(1-tp) then return end
   -- On an actual chain, require the specific opponent link that disabled the attack.
   if D.GetCurrentChain()>0 and (resolving~=re or resolvingPlayer~=rp) then return end
   local c=eg and eg:GetFirst()
   if not fusion(c,tp) or D.GetAttacker()~=c or c:GetAttackAnnouncedCount()<1 then return end
   pending={card=c,field=c:GetFieldID()}
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp)
   resolving=nil resolvingPlayer=nil
   reward(tp)
  end)
  Duel.RegisterEffect(f,0)
 end
end

-- Relic Atlas: Cyber Overdrive (fusion-exclusive bonus).
do
 if Duel.GetFlagEffect(0,0x52414B09)==0 then
  Duel.RegisterFlagEffect(0,0x52414B09,0,0,1)
  local used=false
  local known={[1546123]=true,[74157028]=true,[82315403]=true,[84058253]=true,[64599569]=true,[30275298]=true}
  local function cyber(c)
   return c:IsType(TYPE_FUSION) and (known[c:GetOriginalCode()] or c:IsSetCard(0x1093))
  end
  local function powerbond(re)
   local h=re and re:GetHandler()
   return h and h:GetOriginalCode()==37630732 and h:IsSpell() and re:IsHasType(EFFECT_TYPE_ACTIVATE)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used then return end
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp)
       and c:IsSummonType(SUMMON_TYPE_FUSION) and cyber(c)
       and powerbond(c:GetReasonEffect()) then
     local atk=math.max(0,c:GetBaseAttack())
     if atk>0 then
      local boost=Effect.CreateEffect(c)
      boost:SetType(EFFECT_TYPE_SINGLE)
      boost:SetCode(EFFECT_UPDATE_ATTACK)
      boost:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
      boost:SetValue(atk)
      boost:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
      c:RegisterEffect(boost)
      used=true
      Relic.Flash()
      return
     end
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
