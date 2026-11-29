#!/usr/bin/env python3
"""Generates assets/messages.json from the curated lists below.
Tones: poetic, warm, motivational, wisdom, calm. Categories 1-12 as in the spec.
Also runs duplicate checks. Extend these lists toward the 150+150 target."""
import json, sys, collections
EN = [
(1,'poetic',"The sky changes its colours every morning. You are allowed to change, grow, and become someone new too."),
(3,'poetic',"Somewhere between the dreams you carry and the steps you take, a beautiful life is slowly unfolding."),
(1,'poetic',"Let the morning light remind you that even after the longest night, the world knows how to begin again."),
(3,'poetic',"Not every flower blooms in spring. Not every dream comes true on schedule. Your time is still your own."),
(10,'poetic',"May your heart remain soft, your dreams remain big, and your courage remain stronger than your doubts."),
(2,'warm',"Hey, just a little reminder: You don't have to earn your worth. You were worthy long before your achievements."),
(8,'warm',"I hope someone makes you smile today. And if nobody does, I hope you remember that you can still find reasons to smile."),
(4,'warm',"Take care of the person you see in the mirror. That person has been with you through everything."),
(10,'warm',"May today bring you the kind of happiness that doesn't need a reason."),
(8,'warm',"You deserve conversations that make you smile, people who appreciate you, and moments that make life feel lighter."),
(3,'motivational',"Your future is being built by the little decisions you make today. Make one decision your future self will thank you for."),
(2,'motivational',"You don't need a perfect plan. You need the courage to take the first step and the patience to keep walking."),
(11,'motivational',"Keep going. Quiet progress is still progress, even when nobody is clapping for you."),
(9,'motivational',"One difficult chapter cannot define an entire story. Keep writing."),
(3,'motivational',"Let your ambitions be bigger than your excuses, and your patience be stronger than your impatience."),
(5,'wisdom',"Don't spend your entire life waiting for a perfect day. Learn to find something beautiful in an ordinary one."),
(6,'wisdom',"People may remember what you achieved, but the kindness you leave behind is what makes a life meaningful."),
(7,'wisdom',"Sometimes the strongest thing you can do is slow down, think clearly, and choose peace."),
(4,'wisdom',"Never become so busy proving your worth that you forget to enjoy your life."),
(6,'wisdom',"A meaningful life is not measured only by how far you go, but also by how beautifully you treat people along the way."),
(4,'calm',"Today doesn't need to be impressive. It only needs to be honest, gentle, and yours."),
(5,'warm',"Open a window, take a slow breath, and let the morning remind you that you're still here and still growing."),
(1,'calm',"A slow start is still a start. Take your time and begin when you're ready."),
(7,'calm',"Whatever you're carrying today, you don't have to carry all of it at once."),
(8,'warm',"The people who love you aren't counting your mistakes. They're just glad you exist."),
(11,'motivational',"Consistency isn't glamorous. It's a quiet promise you keep to yourself, one morning at a time."),
(9,'motivational',"You've handled hard days before. That strength didn't disappear overnight."),
(12,'warm',"Celebrate the small win from yesterday, even if only you noticed it."),
(10,'warm',"May your day be filled with good news, good company, and a little good luck."),
(6,'wisdom',"Patience isn't waiting around. It's trusting the process while you keep working."),
(7,'calm',"Let go of one worry this morning. It has been sitting in your mind long enough."),
(8,'warm',"Somebody out there is quietly proud of you. Let that be enough to start your day."),
]
TA = [
(1,'poetic',"விடிந்துவிட்டது... நேற்றின் கவலைகளை கொஞ்சம் ஓரமாக வை. இன்று உனக்காக ஒரு புதிய வானம் காத்திருக்கிறது."),
(3,'poetic',"சில கனவுகள் பூக்க நேரம் எடுக்கும். அதற்காக அந்தக் கனவுகளின் அழகும், உன் முயற்சியின் மதிப்பும் குறைந்துவிடாது."),
(1,'poetic',"இரவு எவ்வளவு நீண்டிருந்தாலும் விடியல் வராமல் போனதில்லை. நம்பிக்கையோடு இரு."),
(6,'poetic',"உன் வாழ்க்கை ஒரு பயணம். மற்றவர்களின் வேகத்தைப் பார்த்து உன் பாதையின் அழகை மறந்துவிடாதே."),
(10,'poetic',"மனதில் நம்பிக்கை இருக்கட்டும்... கண்களில் கனவு இருக்கட்டும்... காலடியில் துணிச்சல் இருக்கட்டும்."),
(4,'warm',"எல்லோருக்காகவும் ஓடிக்கொண்டிருக்கிறாய்... இன்று கொஞ்சம் உனக்காகவும் வாழ்ந்துவிடு."),
(12,'warm',"உன்னை நீயே பாராட்டிக்கொள்ளவும் கற்றுக்கொள். நீ கடந்து வந்த பாதை உனக்கு மட்டும்தான் முழுமையாகத் தெரியும்."),
(8,'warm',"இன்று யாராவது உன்னைப் பார்த்து சிரித்தால், அந்தச் சிரிப்புக்கு ஒரு காரணமாக நீயும் இரு."),
(7,'calm',"உன் மனதுக்கு அமைதி தரும் விஷயங்களுக்கும் கொஞ்சம் நேரம் கொடு. அதுவும் வாழ்க்கையின் ஒரு முக்கியமான வெற்றிதான்."),
(4,'warm',"நீ எல்லோருக்கும் முக்கியமானவராக இருக்க முயற்சிக்கிறாய். உனக்கும் நீ முக்கியமானவராக இரு."),
(11,'motivational',"மெதுவாக நடந்தாலும் பரவாயில்லை... நின்றுவிடாமல் நடப்பதுதான் முக்கியம்."),
(11,'motivational',"உன் முயற்சிகள் இன்று கண்ணுக்குத் தெரியாமல் இருக்கலாம். ஆனால் நாளைய வெற்றிக்கு அவைதான் அடித்தளம்."),
(9,'motivational',"தோல்வி உன் கதையின் முடிவல்ல. இன்னும் எழுதப்படாத பக்கங்கள்தான் உன் வாழ்க்கையில் அதிகம்."),
(2,'motivational',"உன்னால் முடியும் என்ற நம்பிக்கையை மட்டும் விட்டுவிடாதே. மற்றவை எல்லாம் காலப்போக்கில் கற்றுக்கொள்ளலாம்."),
(3,'motivational',"ஒரு சிறிய முயற்சியும் முயற்சிதான். இன்று ஒரு அடி எடுத்து வை. நாளை இன்னொரு அடி."),
(6,'wisdom',"எல்லாவற்றையும் இன்றே புரிந்துகொள்ள வேண்டியதில்லை. சில பதில்கள் காலம் சொல்லும்போதுதான் அழகாக இருக்கும்."),
(6,'wisdom',"வாழ்க்கையில் உயர்வது முக்கியம். ஆனால் உயரும்போது மனிதநேயத்தை இழக்காமல் இருப்பதுதான் இன்னும் முக்கியம்."),
(5,'wisdom',"மகிழ்ச்சி பெரிய விஷயங்களில் மட்டுமில்லை. நிம்மதியான ஒரு காலை, உண்மையான ஒரு சிரிப்பு, அன்பான ஒரு வார்த்தை... இதுவும் வாழ்க்கைதான்."),
(6,'wisdom',"மற்றவர்களின் வாழ்க்கையை அளவுகோலாக வைத்து உன் மகிழ்ச்சியை அளக்காதே. உனக்கான பாதை உனக்கென்று தனித்துவமானது."),
(8,'wisdom',"நல்லது செய்யும் மனதை மட்டும் கைவிடாதே. உலகம் மாறாவிட்டாலும், ஒருவருடைய உலகம் உன்னால் அழகாகலாம்."),
(1,'calm',"இன்றைய நாளை அவசரமில்லாமல் தொடங்கு. உனக்கான நேரம் உன்னிடம்தான் இருக்கிறது."),
(1,'motivational',"நேற்று நடந்ததை மாற்ற முடியாது. ஆனால் இன்றைய காலையை அழகாக்க முடியும்."),
(2,'motivational',"உன் மீது நீ வைக்கும் நம்பிக்கைதான் எல்லா வெற்றிகளுக்கும் முதல் படி."),
(5,'warm',"சின்னச் சின்ன சந்தோஷங்களைக் கொண்டாடு. அவைதான் நாட்களை அழகாக்குகின்றன."),
(7,'calm',"மனதில் உள்ள பாரத்தை இன்று கொஞ்சம் இறக்கி வை. நிம்மதியும் உனக்குச் சொந்தம்தான்."),
(8,'warm',"உன்னை நினைத்து பெருமைப்படுபவர்கள் இருக்கிறார்கள். அதை நினைவில் வைத்துக்கொள்."),
(9,'motivational',"விழுந்தாலும் பரவாயில்லை. எழுந்து நடக்கும் மனதுதான் உன் உண்மையான பலம்."),
(10,'warm',"இன்று உனக்கு நல்ல செய்திகளும், நல்ல மனிதர்களும், நிறைந்த நிம்மதியும் கிடைக்கட்டும்."),
]
out=[]
for base,lang,lst in ((1,'en',EN),(1001,'ta',TA)):
    for i,(c,t,x) in enumerate(lst):
        n=len(x.split())
        out.append({"id":base+i,"lang":lang,"cat":c,"tone":t,"len":"s" if n<=20 else "m" if n<=40 else "l","text":x})
texts=[m["text"] for m in out]
d=[t for t,k in collections.Counter(texts).items() if k>1]
if d: print("DUPLICATES",d); sys.exit(1)
json.dump(out,open("assets/messages.json","w",encoding="utf-8"),ensure_ascii=False,indent=1)
print({l:sum(1 for m in out if m['lang']==l) for l in ('en','ta')},"messages written")
