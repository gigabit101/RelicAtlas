-- Pendulum Parallax: one successful simultaneous Pendulum Summon of two physical Odd-Eyes.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415006)==0 then
  Duel.RegisterFlagEffect(0,0x52415006,0,0,1)
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() or not eg then return end
   local seen,n={},0
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsMonster() and c:IsOwner(tp) and c:IsControler(tp)
      and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_PENDULUM)
      and (c:GetOriginalType()&TYPE_MONSTER)~=0 and c:IsOriginalSetCard(0x99) then
     local k=c:GetCardID()
     if not seen[k] then
      seen[k]=true
      n=n+1
      if n>=2 then
       used=D.GetTurnCount()
       Relic.Flash()
       D.Recover(tp,800,REASON_EFFECT)
       return
      end
     end
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
