Scriptname sslObjectFactory extends sslSystemLibrary

int Function Male() Global
	Return 0
EndFunction

int Function Female() Global
	Return 1
EndFunction

int Function MaleFemale() Global
	Return -1
EndFunction

int Function Creature() Global
	Return 2
EndFunction

int Function CreatureMale() Global
	Return 2
EndFunction

int Function CreatureFemale() Global
	Return 3
EndFunction

int Function Vaginal() Global
	Return 1
EndFunction

int Function Oral() Global
	Return 2
EndFunction

int Function Anal() Global
	Return 3
EndFunction

int Function VaginalOral() Global
	Return 4
EndFunction

int Function VaginalAnal() Global
	Return 5
EndFunction

int Function OralAnal() Global
	Return 6
EndFunction

int Function VaginalOralAnal() Global
	Return 7
EndFunction

Sound Function Squishing() Global
	Return None
EndFunction

Sound Function Sucking() Global
	Return None
EndFunction

Sound Function SexMix() Global
	Return None
EndFunction

Sound Function Squirting() Global
	Return None
EndFunction

int Function Phoneme() Global
	Return 0
EndFunction

int Function Modifier() Global
	Return 1
EndFunction

int Function Expression() Global
	Return 2
EndFunction

sslBaseAnimation[] Function GetOwnerAnimations(Form Owner)
	Int[] ids = SexLabInterface.AnimsOwnedBy(Owner)
	sslBaseAnimation[] out = sslUtility.AnimationArray(ids.Length)
	Int i = 0
	While i < ids.Length
		out[i] = SexLabInterface.AnimProxy(ids[i])
		i += 1
	EndWhile
	Return out
EndFunction

sslBaseAnimation Function NewAnimation(string Token, Form Owner)
	Return SexLabInterface.AnimProxy(SexLabInterface.AnimRegister(Token, Owner))
EndFunction

sslBaseAnimation Function GetSetAnimation(string Token, string Callback, Form Owner)
	sslBaseAnimation found = GetAnimation(Token)
	If found || Callback == ""
		Return found
	EndIf
	found = NewAnimation(Token, Owner)
	If found
		SendCallback(Callback, found.RequestID, Owner)
	EndIf
	Return found
EndFunction

sslBaseAnimation Function NewAnimationCopy(string Token, sslBaseAnimation CopyFrom, Form Owner)
	sslBaseAnimation made = NewAnimation(Token, Owner)
	If made && CopyFrom
		SexLabInterface.AnimCopy(made.RequestID, CopyFrom.RequestID)
	EndIf
	Return made
EndFunction

sslBaseAnimation Function GetAnimation(string Token)
	Return SexLabInterface.AnimProxy(SexLabInterface.AnimByToken(Token))
EndFunction

int Function FindAnimation(string Token)
	Int id = SexLabInterface.AnimByToken(Token)
	If id == 0
		Return -1
	EndIf
	Return id
EndFunction

bool Function HasAnimation(string Token)
	Return SexLabInterface.AnimByToken(Token) != 0
EndFunction

bool Function ReleaseAnimation(string Token)
	Int id = SexLabInterface.AnimByToken(Token)
	If id == 0
		Return False
	EndIf
	SexLabInterface.AnimRelease(id)
	Return True
EndFunction

int Function ReleaseOwnerAnimations(Form Owner)
	Int[] ids = SexLabInterface.AnimsOwnedBy(Owner)
	Int i = 0
	While i < ids.Length
		SexLabInterface.AnimRelease(ids[i])
		i += 1
	EndWhile
	Return ids.Length
EndFunction

sslBaseAnimation Function MakeAnimationRegistered(string Token)
	Return GetAnimation(Token)
EndFunction

sslBaseVoice[] Function GetOwnerVoices(Form Owner)
	sslBaseVoice[] nothing
	Return nothing
EndFunction

sslBaseVoice Function NewVoice(string Token, Form Owner)
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "token.voice." + Token, "1")
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "owner.voice." + Token, Owner.GetFormID() as String)
	Return SexLabInterface.MakeVoice(Token)
EndFunction

sslBaseVoice Function GetSetVoice(string Token, string Callback, Form Owner)
	Return NewVoice(Token, Owner)
EndFunction

sslBaseVoice Function NewVoiceCopy(string Token, sslBaseVoice CopyFrom, Form Owner)
	Return NewVoice(Token, Owner)
EndFunction

sslBaseVoice Function GetVoice(string Token)
	If !HasVoice(Token)
		Return None
	EndIf
	Return SexLabInterface.MakeVoice(Token)
EndFunction

int Function FindVoice(string Token)
	Return SexLabInterface.StringIndex(SexLabInterface.GetFormKeys(SexLabInterface.AnnotationStore(), "token.voice."), Token)
EndFunction

bool Function HasVoice(string Token)
	Return SexLabInterface.GetFormValue(SexLabInterface.AnnotationStore(), "token.voice." + Token) != ""
EndFunction

bool Function ReleaseVoice(string Token)
	If !HasVoice(Token)
		Return False
	EndIf
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "token.voice." + Token, "")
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "owner.voice." + Token, "")
	Return True
EndFunction

int Function ReleaseOwnerVoices(Form Owner)
	Return SexLabInterface.ReleaseOwned("voice", Owner)
EndFunction

sslBaseVoice Function MakeVoiceRegistered(string Token)
	Return GetVoice(Token)
EndFunction

sslBaseExpression[] Function GetOwnerExpressions(Form Owner)
	sslBaseExpression[] nothing
	Return nothing
EndFunction

sslBaseExpression Function NewExpression(string Token, Form Owner)
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "token.expr." + Token, "1")
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "owner.expr." + Token, Owner.GetFormID() as String)
	Return SexLabInterface.MakeExpression(Token)
EndFunction

sslBaseExpression Function GetSetExpression(string Token, string Callback, Form Owner)
	Return NewExpression(Token, Owner)
EndFunction

sslBaseExpression Function NewExpressionCopy(string Token, sslBaseExpression CopyFrom, Form Owner)
	Return NewExpression(Token, Owner)
EndFunction

sslBaseExpression Function GetExpression(string Token)
	If !HasExpression(Token)
		Return None
	EndIf
	Return SexLabInterface.MakeExpression(Token)
EndFunction

int Function FindExpression(string Token)
	Return SexLabInterface.StringIndex(SexLabInterface.GetFormKeys(SexLabInterface.AnnotationStore(), "token.expr."), Token)
EndFunction

bool Function HasExpression(string Token)
	Return SexLabInterface.GetFormValue(SexLabInterface.AnnotationStore(), "token.expr." + Token) != ""
EndFunction

bool Function ReleaseExpression(string Token)
	If !HasExpression(Token)
		Return False
	EndIf
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "token.expr." + Token, "")
	SexLabInterface.SetFormValue(SexLabInterface.AnnotationStore(), "owner.expr." + Token, "")
	Return True
EndFunction

int Function ReleaseOwnerExpressions(Form Owner)
	Return SexLabInterface.ReleaseOwned("expr", Owner)
EndFunction

sslBaseExpression Function MakeExpressionRegistered(string Token)
	Return GetExpression(Token)
EndFunction

Function SendCallback(string Token, int Slot, Form CallbackForm = none, ReferenceAlias CallbackAlias = none) Global
	If CallbackForm
		CallbackForm.RegisterForModEvent(Token, Token)
	EndIf
	If CallbackAlias
		CallbackAlias.RegisterForModEvent(Token, Token)
	EndIf
	Int eid = ModEvent.Create(Token)
	If eid
		ModEvent.PushInt(eid, Slot)
		ModEvent.Send(eid)
	EndIf
	Utility.WaitMenuMode(0.5)
	If CallbackForm
		CallbackForm.UnregisterForModEvent(Token)
	EndIf
	If CallbackAlias
		CallbackAlias.UnregisterForModEvent(Token)
	EndIf
EndFunction

Function Setup()
EndFunction

Function Cleanup()
EndFunction

sslBaseAnimation Function CopyAnimation(sslBaseAnimation Copy, sslBaseAnimation Orig)
	If Copy && Orig
		SexLabInterface.AnimCopy(Copy.RequestID, Orig.RequestID)
	EndIf
	Return Copy
EndFunction

sslBaseVoice Function CopyVoice(sslBaseVoice Copy, sslBaseVoice Orig)
	Return Copy
EndFunction

sslBaseExpression Function CopyExpression(sslBaseExpression Copy, sslBaseExpression Orig)
	Return Copy
EndFunction

int Function Misc() Global
	Return 0
EndFunction

int Function Sexual() Global
	Return 1
EndFunction

int Function Foreplay() Global
	Return 2
EndFunction

