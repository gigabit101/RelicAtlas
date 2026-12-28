-- Blood Pact: a real Tribute Summon or inherent D-HERO summon paid with a D-HERO.
do
 if Duel.GetFlagEffect(0,0x52414D07)==0 then
  Duel.RegisterFlagEffect(0,0x52414D07,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending=nil
  local function destiny(c)
   return c and c:IsMonster() and c:IsSetCard(0xc008)
  end
  local function reward(tp)
   if used==D.GetTurnCount() then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Recover(tp,800,REASON_EFFECT)
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SUMMON_SUCCESS,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   local reason=REASON_RELEASE|REASON_MATERIAL|REASON_SUMMON
   for c in eg:Iter() do
    if c:IsControler(tp) and c:IsSummonPlayer(tp) and destiny(c) and c:IsSummonType(SUMMON_TYPE_TRIBUTE) then
     for m in c:GetMaterial():Iter() do
      if destiny(m) and (m:GetReason()&reason)==reason and m:GetReasonPlayer()==tp
        and m:GetReasonCard()==c then
       reward(tp)
       return
      end
     end
    end
   end
  end)
  -- Actual Plasma/Dogma scripts pay REASON_COST, not REASON_MATERIAL.
  -- Require the exact inherent summon procedure's reason effect, and a
  -- successful summon of that same physical Destiny HERO. Ordinary costs do
  -- not have EFFECT_SPSUMMON_PROC and cannot qualify.
  register(EVENT_RELEASE,function(e,tp,eg,ep,ev,re,r,rp)
   if rp~=tp or not re or re:GetCode()~=EFFECT_SPSUMMON_PROC or D.GetCurrentChain()~=0 then return end
   pending=nil
   local h=re:GetHandler()
   if not destiny(h) or not h:IsControler(tp) then return end
   local reason=REASON_RELEASE|REASON_COST
   for m in eg:Iter() do
    if destiny(m) and (m:GetReason()&reason)==reason and m:GetReasonPlayer()==tp
      and m:GetReasonEffect()==re and m:IsPreviousLocation(LOCATION_MZONE) then
     pending={effect=re,card=h}
     break
    end
   end
  end)
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg,ep,ev,re,r,rp)
   local claim=pending
   pending=nil
   if not claim or re~=claim.effect or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c==claim.card and destiny(c) and c:IsControler(tp) and c:IsSummonPlayer(tp)
      and c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:GetReasonEffect()==re then
     reward(tp)
     return
    end
   end
  end)
  register(EVENT_CHAIN_END,function()
   if pending and not pending.card:IsLocation(LOCATION_MZONE) then pending=nil end
  end)
 end
end
