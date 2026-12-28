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

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414C04
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local flag=0x52414C54
  local function eligible(c,p)
   return c:IsControler(1-p) and c:IsLocation(LOCATION_SZONE|LOCATION_FZONE)
    and c:IsFacedown() and c:IsSpellTrap()
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_BATTLE_DAMAGE)
  e:SetOperation(function(e,tp,eg,ep,ev)
   local turn=D.GetTurnCount()
   if used==turn or ep~=(1-tp) or ev<=0 then return end
   local a,t=D.GetAttacker(),D.GetAttackTarget()
   local source=a and a:IsControler(tp) and a or t
   -- Printed Blue-Eyes White Dragon, including its alternate art IDs, not alternative names.
   if not source or not source:IsControler(tp) or source:GetOriginalCodeRule()~=89631139 then return end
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

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414C09
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[23995346]=true,[56532353]=true,[43228023]=true}
  local n=2
  local given={}
  local used=false
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION) and c:IsCode(89631139)
  end
  local function valid(fc,tp,e)
   local g=D.GetMatchingGroup(candidate,tp,LOCATION_MZONE,0,nil,fc,tp)
   local function rescon(sg,e,p,mg)
    return D.GetLocationCountFromEx(p,p,sg,fc)>0
   end
   return g,rescon
  end
  local function grant()
   if not aux.SelectUnselectGroup or not EFFECT_SPSUMMON_PROC then return end
   for fc in Duel.GetMatchingGroup(Card.IsType,0,LOCATION_EXTRA,0,nil,TYPE_FUSION):Iter() do
    if not given[fc] and recipes[fc:GetOriginalCode()] then
     -- Known recipes have no additional summon condition or inherent summon procedure.
     -- Never rewrite or circumvent any unknown/native restriction introduced by an update.
     if not fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION) and not fc:GetCardEffect(EFFECT_SPSUMMON_PROC) then
      given[fc]=true
      local proc=Effect.CreateEffect(fc)
      proc:SetType(EFFECT_TYPE_FIELD)
      proc:SetCode(EFFECT_SPSUMMON_PROC)
      proc:SetProperty(EFFECT_FLAG_UNCOPYABLE)
      proc:SetRange(LOCATION_EXTRA)
      proc:SetValue(SUMMON_TYPE_FUSION)
      proc:SetCondition(function(e,c)
       if not c then return true end
       if used or not recipes[c:GetOriginalCode()] or c:GetCardEffect(EFFECT_SPSUMMON_CONDITION) then return false end
       for _,other in ipairs({c:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do if other~=e then return false end end
       local tp=c:GetControler()
       local g,rescon=valid(c,tp,e)
       return aux.SelectUnselectGroup(g,e,tp,n,n,rescon,0)
      end)
      proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
       if used or not c then return false end
       local g,rescon=valid(c,tp,e)
       if not aux.SelectUnselectGroup(g,e,tp,n,n,rescon,0) then return false end
       local sg=aux.SelectUnselectGroup(g,e,tp,n,n,rescon,1,tp,HINTMSG_RELEASE,nil,nil,true)
       if not sg or #sg~=n or not rescon(sg,e,tp,g) then return false end
       sg:KeepAlive()
       e:SetLabelObject(sg)
       return true
      end)
      proc:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
       local materials=e:GetLabelObject()
       if not materials then return end
       used=true
       c:SetMaterial(materials)
       D.Release(materials,REASON_COST|REASON_MATERIAL|REASON_FUSION)
       materials:DeleteGroup()
       e:SetLabelObject(nil)
       Relic.Flash()
      end)
      fc:RegisterEffect(proc)
     end
    end
   end
  end
  grant()
  for _,code in ipairs({EVENT_PHASE_START|PHASE_DRAW,EVENT_TO_DECK}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(grant)
   Duel.RegisterEffect(e,0)
  end
 end
end
