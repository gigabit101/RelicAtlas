do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241444d
 if Duel.GetFlagEffect(0,guard)~=0 then return end
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local recipes={
  [13293158]=function(c,fc) return c:IsCode(21844576,86188410) end,
  [21947653]=function(c,fc) return c:IsCode(20721928,84327329) end,
  [22160245]=function(c,fc) return c:IsCode(58932615,21844576) end,
  [50282757]=function(c,fc) return c:IsCode(84327329,58932615) end,
  [58332301]=function(c,fc) return c:IsRace(RACE_FIEND|RACE_ROCK,fc,SUMMON_TYPE_FUSION,fc:GetControler()) end,
  [86676862]=function(c,fc) return c:IsCode(58554959) or (c:IsRace(RACE_FIEND,fc,SUMMON_TYPE_FUSION,fc:GetControler()) and c:IsLevelAbove(6)) end,
  [86165817]=function(c,fc) return c:IsSetCard(0x6008,fc,SUMMON_TYPE_FUSION,fc:GetControler()) or c:IsLevelAbove(5) end
 }
 local given={} local used=-1
 local function candidate(c,fc,tp)
  local rule=recipes[fc:GetOriginalCode()]
  return rule and c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsReleasable() and
   c:IsCanBeFusionMaterial(fc) and rule(c,fc) and D.GetLocationCountFromEx(tp,tp,c,fc)>0
 end
 local function grant()
  if not aux.EvilHeroLimit or not EFFECT_SPSUMMON_PROC then return end
  for fc in Duel.GetMatchingGroup(Card.IsType,0,LOCATION_EXTRA,0,nil,TYPE_FUSION):Iter() do
   if not given[fc] and recipes[fc:GetOriginalCode()] then
    local limits={}
    for _,e in ipairs({fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION)}) do
     if e:GetValue()==aux.EvilHeroLimit then limits[#limits+1]=e end
    end
    -- Fail closed on a different card implementation; never remove an unknown restriction.
    if #limits>0 then
     given[fc]=true
     local proc=Effect.CreateEffect(fc)
     proc:SetType(EFFECT_TYPE_FIELD)
     proc:SetCode(EFFECT_SPSUMMON_PROC)
     proc:SetProperty(EFFECT_FLAG_UNCOPYABLE)
     proc:SetRange(LOCATION_EXTRA)
     proc:SetValue(SUMMON_TYPE_FUSION)
     proc:SetCondition(function(e,c)
      if not c then return true end
      if used==D.GetTurnCount() then return false end
      local tp=c:GetControler()
      return D.IsExistingMatchingCard(candidate,tp,LOCATION_MZONE,0,1,nil,c,tp)
     end)
     proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
      local g=D.GetMatchingGroup(candidate,tp,LOCATION_MZONE,0,nil,c,tp)
      if #g==0 then return false end
      D.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
      local selected=g:Select(tp,1,1,true,nil)
      if not selected or #selected~=1 then return false end
      selected:KeepAlive()
      e:SetLabelObject(selected)
      return true
     end)
     proc:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
      local materials=e:GetLabelObject()
      if not materials then return end
      used=D.GetTurnCount()
      c:SetMaterial(materials)
      D.Release(materials,REASON_COST|REASON_MATERIAL|REASON_FUSION)
      materials:DeleteGroup()
      e:SetLabelObject(nil)
      Relic.Flash()
     end)
     for _,limit in ipairs(limits) do
      local original=limit:GetValue()
      limit:SetValue(function(e,se,sp,st,...)
       if se==proc and (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION then return true end
       if not se then return false end
       return original(e,se,sp,st,...)
      end)
     end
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