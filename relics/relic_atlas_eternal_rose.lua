-- Relic Atlas: Thorned Sanctuary.
-- Apply only while the genuine Black Rose Dragon field-wipe chain link resolves.
do
 if Duel.GetFlagEffect(0,0x52414A01)==0 then
  Duel.RegisterFlagEffect(0,0x52414A01,0,0,1)
  local used=false
  local function eligible(c,rose)
   return c~=rose and c:IsFaceup() and c:IsRace(RACE_PLANT)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_CHAIN_SOLVING)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used or rp~=0 or not re then return end
   -- Thorn Garden's fusion bonus takes precedence on its first wipe.
   if Duel.GetFlagEffect(0,0x52414A59)>0 and (Duel.GetFlagEffect(0,0x52414A19)==0 or Duel.GetFlagEffectLabel(rp,0x52414A29)==ev) then return end
   local rose=re:GetHandler()
   if not rose or rose:GetOriginalCode()~=73580471 or re:GetCode()~=EVENT_SPSUMMON_SUCCESS
      or re:GetDescription()~=aux.Stringid(73580471,0) or not re:IsHasCategory(CATEGORY_DESTROY) then return end
   local candidates=Duel.GetMatchingGroup(eligible,0,LOCATION_MZONE,0,nil,rose)
   if #candidates==0 then return end
   -- Group selection takes the absolute activating player, not a wrapped Duel API.
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_FACEUP)
   local c=candidates:Select(rp,0,1,nil):GetFirst()
   if not c then return end
   local protect=Effect.CreateEffect(c)
   protect:SetType(EFFECT_TYPE_SINGLE)
   protect:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
   protect:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   protect:SetValue(function(e,te) return te==re end)
   protect:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_CHAIN)
   c:RegisterEffect(protect)
   used=true
   Relic.Flash()
  end)
  Duel.RegisterEffect(e,0)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414A02
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending=false
  local function eligible(c,p)
   return c:IsFaceup() and c:IsOwner(p) and c:IsMonster()
     and c:IsRace(RACE_PLANT) and c:IsAbleToGrave()
  end
  local function reward(p)
   if not pending or used==D.GetTurnCount() then return end
   pending=false
   if not D.IsExistingMatchingCard(eligible,p,LOCATION_REMOVED,0,1,nil,p) then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
   local c=D.SelectMatchingCard(p,eligible,p,LOCATION_REMOVED,0,1,1,nil,p):GetFirst()
   if not c then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.SendtoGrave(c,REASON_EFFECT)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local re=c:GetReasonEffect()
    local h=re and re:GetHandler()
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp and c:IsPreviousControler(1-tp)
      and h and h:IsMonster() and h:IsSetCard(0x1123) then
     pending=true
     break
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
