do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414C03
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending=false
  local function main_phase(p)
   local phase=D.GetCurrentPhase()
   return D.GetTurnPlayer()==p and (phase==PHASE_MAIN1 or phase==PHASE_MAIN2)
  end
  local function eligible(c)
   return c:IsMonster() and c:IsType(TYPE_TUNER) and c:IsAttribute(ATTRIBUTE_LIGHT)
    and c:IsLevel(1) and c:IsSummonable(true,nil)
  end
  local function reward(p)
   local turn=D.GetTurnCount()
   if not pending then return end
   pending=false
   if used==turn or not main_phase(p) or D.GetLocationCount(p,LOCATION_MZONE)<=0 then return end
   local g=D.GetMatchingGroup(eligible,p,LOCATION_HAND,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_SUMMON)
   local c=g:Select(p,0,1,nil):GetFirst()
   if not c or not c:IsLocation(LOCATION_HAND) or not eligible(c) or not main_phase(p) then return end
   -- An attempted bonus Normal Summon uses the relic even if subsequently negated.
   -- true, nil is the native ignore_count form (Cards such as Arrivalrivals use it).
   used=turn
   Relic.Flash()
   D.Summon(p,c,true,nil)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() or not main_phase(tp) then return end
   for c in eg:Iter() do
    if c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsOwner(tp)
     and c:IsSetCard(0xDD) and c:IsSummonLocation(LOCATION_GRAVE)
     and c:IsPreviousControler(tp) then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local e2=Effect.GlobalEffect()
  e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e2:SetCode(EVENT_CHAIN_END)
  e2:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(e2,0)
 end
end
