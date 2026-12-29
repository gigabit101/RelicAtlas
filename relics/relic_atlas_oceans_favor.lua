-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415601
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function umi(c) return c and c:IsCode(22702055) end
local function ocean(p)
 local c=D.GetFieldCard(p,LOCATION_FZONE,0)
 return c and c:IsFaceup() and c:IsOwner(p) and c:GetOriginalCode()==295517 and not c:IsDisabled()
end
local function smallwater(c,p) return c:IsOwner(p) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsMonster() and c:GetLevel()>0 and c:GetLevel()<=4 and not c:IsType(TYPE_TOKEN) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_SUMMON_SUCCESS,function(e,tp,eg)
 if used==D.GetTurnCount() or not ocean(tp) then return end
 for c in eg:Iter() do
  if c:IsOwner(tp) and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsAttribute(ATTRIBUTE_WATER) and c:GetOriginalLevel()==5 and c:IsSummonLocation(LOCATION_HAND) and not c:IsSummonType(SUMMON_TYPE_TRIBUTE) and #c:GetMaterial()==0 then
   used=D.GetTurnCount() Relic.Flash() D.Recover(tp,500,REASON_EFFECT)
   if D.GetFlagEffect(tp,0x52415609)>0 and D.GetFlagEffect(tp,0x52415619)==0 and D.GetLocationCount(tp,LOCATION_MZONE)>0 then
    local g=D.GetMatchingGroup(function(m) return smallwater(m,tp) and not m:IsHasEffect(EFFECT_NECRO_VALLEY) and m:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end,tp,LOCATION_GRAVE,0,nil)
    if #g>0 then
     Relic.Show() if D.SelectYesNo(tp,94) then D.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON) local m=g:Select(tp,1,1,nil):GetFirst()
      if m and D.SpecialSummon(m,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then D.RegisterFlagEffect(tp,0x52415619,0,0,1) Relic.Flash() end
     end
    end
   end
   return
  end
 end
end)
 end
end
