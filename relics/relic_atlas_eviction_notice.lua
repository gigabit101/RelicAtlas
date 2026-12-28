-- Relic Atlas: Eviction Notice.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D01)==0 then
  Duel.RegisterFlagEffect(0,0x52414D01,0,0,1)
  local used=-1
  local pending=false
  local function eligible(c,p)
   local code=c:GetOriginalCode()
   return c:IsSummonPlayer(p) and c:IsSummonType(SUMMON_TYPE_FUSION)
     and c:IsType(TYPE_FUSION) and (code==90140980 or code==40391316 or c:IsOriginalCodeRule(90140980,40391316))
  end
  local function available(p)
   local mask=0
   for i=0,4 do
    if not D.GetFieldCard(1-p,LOCATION_MZONE,i) and D.CheckLocation(1-p,LOCATION_MZONE,i) then
     mask=mask|(1<<(16+i))
    end
   end
   return mask
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   -- Fusion bonus is first priority; an overlapping base charge remains unused.
   if D.GetFlagEffect(tp,0x52414D5A)>0 and D.GetFlagEffect(tp,0x52414D1A)==0 then return end
   for c in eg:Iter() do if eligible(c,tp) then pending=true return end end
  end)
  Duel.RegisterEffect(e,0)
  local after=Effect.GlobalEffect()
  after:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  after:SetCode(EVENT_ADJUST)
  after:SetOperation(function(e,tp)
   if not pending or D.GetCurrentChain()~=0 then return end
   pending=false
   if used==D.GetTurnCount() then return end
   local mask=available(tp)
   if mask==0 then return end
   Relic.Show()
   if not D.SelectYesNo(tp,aux.Stringid(90140980,0)) then return end
   local chosen=D.SelectDisableField(tp,1,0,LOCATION_MZONE,0xffffffff~mask)
   if not chosen or chosen==0 or (chosen&mask)~=chosen then return end
   local lock=Effect.GlobalEffect()
   lock:SetType(EFFECT_TYPE_FIELD)
   lock:SetCode(EFFECT_DISABLE_FIELD)
   lock:SetOperation(function() return chosen end)
   lock:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN,D.GetTurnPlayer()==1-tp and 2 or 1)
   D.RegisterEffect(lock,tp)
   used=D.GetTurnCount()
   -- EVENT_ADJUST registers the lock after the initial zone refresh; request another pass.
   if D.Readjust then D.Readjust() end
   Relic.Flash()
  end)
  Duel.RegisterEffect(after,0)
 end
end
