do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414905
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending={}
  local function ready(c,p)
   return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and c:IsOwner(p)
     and c:IsMonster() and c:IsAbleToGrave()
  end
  local function material(c)
   if c:IsPreviousLocation(LOCATION_MZONE) then
    return (c:GetPreviousTypeOnField()&TYPE_TUNER)==0
   end
   return not c:IsType(TYPE_TUNER)
  end
  local function reward(p)
   if used==D.GetTurnCount() or not next(pending) then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(function(c)
    return ready(c,p) and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_REMOVED,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
   local c=g:Select(p,1,1,nil):GetFirst()
   if not c then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.SendtoGrave(c,REASON_EFFECT)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) then
     local mg=c:GetMaterial()
     if mg:IsExists(function(m) return m:IsSetCard(0x1017) end,1,nil) then
      for m in mg:Iter() do
       if ready(m,tp) and material(m) and m:IsReason(REASON_SYNCHRO) and m:IsReason(REASON_MATERIAL) then
        pending[m:GetCardID()]=m:GetFieldID()
       end
      end
     end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414906
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending={}
  local function ready(c,p)
   return c:IsFaceup() and c:IsControler(p) and c:IsLocation(LOCATION_MZONE)
    and c:IsMonster() and c:IsSetCard(0x1017) and c:IsType(TYPE_TUNER)
    and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()>0 and c:GetLevel()<=13
  end
  local function reward(p)
   if used==D.GetTurnCount() or not next(pending) then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(function(c)
    return ready(c,p) and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_MZONE,0,nil)
   if #g==0 then return end
   Relic.Show()
   if not D.SelectYesNo(p,94) then return end
   local c=g:GetFirst()
   if #g>1 then
    D.Hint(HINT_SELECTMSG,p,HINTMSG_FACEUP)
    c=g:Select(p,1,1,nil):GetFirst()
   end
   if not c then return end
   local level=c:GetLevel()
   local options={}
   if level>1 and level-1<=12 then options[#options+1]=level-1 end
   if level+1<=12 then options[#options+1]=level+1 end
   if #options==0 then return end
   local value=options[1]
   if #options>1 then
    D.Hint(HINT_SELECTMSG,p,HINTMSG_LVRANK)
    value=D.AnnounceNumber(p,table.unpack(options))
   end
   if value~=level-1 and value~=level+1 then return end
   local e=Effect.CreateEffect(c)
   e:SetType(EFFECT_TYPE_SINGLE)
   e:SetCode(EFFECT_UPDATE_LEVEL)
   e:SetValue(value-level)
   e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
   c:RegisterEffect(e)
   used=D.GetTurnCount()
   Relic.Flash()
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_NORMAL) and ready(c,tp) then
     pending[c:GetCardID()]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end
