-- Sapphire Reserve: opponents destroy stored Crystal Beast, one draw per turn.
do
 if Duel.GetFlagEffect(0,0x52414B06)==0 then
  Duel.RegisterFlagEffect(0,0x52414B06,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local spellType=TYPE_SPELL|TYPE_CONTINUOUS
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() or D.GetFieldGroupCount(tp,LOCATION_DECK,0)<2
     or not D.IsPlayerCanDraw(tp,1) then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Draw(tp,1,REASON_EFFECT)
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_DESTROYED,function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   for c in eg:Iter() do
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
      and c:IsPreviousPosition(POS_FACEUP)
      and c:IsOriginalType(TYPE_MONSTER) and c:IsSetCard(0x1034)
      and (c:GetPreviousTypeOnField()&spellType)==spellType then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
