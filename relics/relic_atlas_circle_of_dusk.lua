-- Circle of Dusk: reward the real Dark Magical Circle banish.
do
 if Duel.GetFlagEffect(0,0x52414C05)==0 then
  Duel.RegisterFlagEffect(0,0x52414C05,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local function reward(tp)
   if not pending then return end
   pending=false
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
  register(EVENT_REMOVE,function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   for c in eg:Iter() do
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp
      and c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_ONFIELD) then
     local re=c:GetReasonEffect()
     local h=re and re:GetHandler()
     if h and h:GetOriginalCode()==47222536 and h:IsOriginalType(TYPE_SPELL)
       and re:IsHasType(EFFECT_TYPE_TRIGGER_O)
       and (re:GetCode()==EVENT_SUMMON_SUCCESS or re:GetCode()==EVENT_SPSUMMON_SUCCESS)
       and re:IsHasCategory(CATEGORY_REMOVE) then
      pending=true
      break
     end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
