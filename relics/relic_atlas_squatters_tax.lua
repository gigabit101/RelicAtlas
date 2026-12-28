do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414D02
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local function squatter(c)
   local code=c:GetOriginalCodeRule()
   return c:IsFaceup() and c:IsMonster() and (code==90140980 or code==40391316)
  end
  local function tax(e,tp,eg)
   local turn=D.GetTurnCount()
   if used==turn or not eg:IsExists(function(c) return c:IsSummonPlayer(1-tp) end,1,nil) then return end
   if not D.IsExistingMatchingCard(squatter,tp,LOCATION_MZONE,0,1,nil) then return end
   used=turn
   Relic.Flash()
   D.Damage(1-tp,400,REASON_EFFECT)
  end
  for _,code in ipairs({EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(tax)
   Duel.RegisterEffect(e,0)
  end
 end
end
