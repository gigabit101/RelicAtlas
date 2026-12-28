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
