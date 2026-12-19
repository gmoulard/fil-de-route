#!/usr/bin/env python3
"""Fabrique site/index.html et site/en/index.html (site de présentation, TODO-6.3).

Usage : python3 outils/site.py site
"""
import sys
T={
'fr':dict(
lang='fr',root='',autre='en/',autrelang='en',autrelib='English',
title='Roadlink',desc="Roadlink, le road book gratuit de vos aventures : partez l'esprit tranquille, vos amis voient où vous êtes et savent que tout va bien. En cours de développement.",
nav=[('#pour-qui','Pour qui'),('#fonctions','Fonctionnalités'),('#comment','Comment ça marche'),('#tarifs','Tarifs'),('#faq','FAQ'),('#nautilink','NautiLink'),('#a-propos','À propos')],
cta='Bientôt',badge='En développement',
h1=["Partez l'esprit tranquille.","Racontez vos aventures."],
slogan="Roadlink, le road book gratuit de vos aventures.",
ruban1="<b>Gratuit</b> : partez sans limite de temps",
ruban2="<b>En développement</b> : rien n'est encore à installer",
decouvrir='Découvrir Roadlink',
strip=[('#rassurer','Tout va bien'),('#partage','Vos amis vous suivent'),('#moments','Moments'),('#sos','SOS et veille'),('#book','Logbook et book'),('#hors-ligne','Sans réseau')],
apercu_alt="Départ, sortie en cours, page de suivi et book",
apercu_note="Maquettes : l'application est en cours de développement.",
card_h="Une application simple, pour partir à pied, en roller, à vélo ou autrement",
checks=["Vos amis voient où vous êtes et savent que tout va bien","« Tout va bien » rassure d'un geste","Une photo, une note ou un message vocal, quand vous en avez envie","Chaque sortie rejoint votre book d'aventures"],
f_kick='Fonctions',f_h='Rassurer sans pister, partager par envie',
f_p="Roadlink est une application mobile pour partir l'esprit tranquille. Vos amis voient où vous êtes et savent que tout va bien. Vous partagez un moment quand vous en avez envie, et chaque sortie rejoint votre book d'aventures.",
feats=[('rassurer','Tout va bien','Un point part toutes les 5 minutes, écran éteint compris. « Tout va bien » rassure vos amis d\'un geste, sans confirmation.',''),
('partage','Vos amis, vos règles','Une seule liste d\'amis, invités par e-mail ou par SMS. Accès à toutes vos aventures ou à une seule, retiré à tout moment.',''),
('moments','Moments','« Note », « Photo » et « Voix » partagent un moment quand vous le décidez. Sinon, l\'application n\'envoie rien à votre place.',''),
('sos','SOS et veille','Un bouton rouge, une confirmation, et tous vos amis sont prévenus. Si vous ne pouvez plus le presser, le téléphone demande « Tout va bien ? » ; sans réponse, vos amis sont prévenus.','sos'),
('book','Logbook et book','Le logbook note chaque étape. Le book réunit toutes vos aventures : carte générale, kilomètres, durée, par année et par type de sortie.',''),
('vitesse','Vitesse et cap','Vitesse en km/h et boussole, en pleine page, avec un mode nuit.',''),
('hors-ligne','Sans réseau','Tout est gardé sur le téléphone et part au retour du réseau.',''),
('plusieurs','À plusieurs','Une aventure commune entre plusieurs comptes.','')],
c_kick='Comment ça marche',c_h='Un voyageur en route, des amis qui suivent',
c_p="Chacun peut être l'un ou l'autre : voyageur quand il part, ami quand il garde un œil sur un proche.",
r1h='Le voyageur, sur son téléphone',r1=["Il choisit un type de sortie, « Balade », « Marche », « Roller », « Vélo » ou un autre, et touche « Partir ».","Un point part toutes les 5 minutes ; « Tout va bien » rassure d'un geste.","Il partage un moment quand il en a envie ; en cas de problème, il touche « SOS ».","Au retour, « Je suis rentré » : l'aventure rejoint son book."],
r2h="L'ami, sur la page de suivi",r2=["Il reçoit le départ par e-mail ou par SMS, avec le lien de l'aventure.","Il voit des phrases simples avec leur heure, la carte et les moments.","Il est prévenu en cas de SOS, ou si le voyageur ne répond plus.","Il ne peut rien modifier."],
i_kick='Installer',i_h='Bientôt sur iPhone et sur Android',
i_p="Roadlink est en cours de développement : rien n'est encore à installer. Le code et la spécification sont publics sur GitHub.",
i_btn='Suivre le projet sur GitHub',
t_kick='Gratuit',t_h='Partir est gratuit, sans limite',
t_p="Partez aussi longtemps et aussi souvent que vous voulez, sans payer. Seul ce qui coûte à la plateforme est limité sans abonnement.",
gratuit='Version gratuite',
g_list=["Sorties, tracés, notes écrites, book et statistiques, sans limite.","« Tout va bien » et points pour vos amis, sans limite.","Suivre un proche.","Photos et messages vocaux gardés au moins 7 jours, puis effacés si la place manque.","SOS par e-mail, notification et SMS de votre téléphone, toujours possible."],
abo='Abonnement',abo_prix='15 € pour 10 ans',abo_p='Une seule formule, payée une fois :',
a_list=["photos et messages vocaux gardés sans limite de durée ;","SMS envoyés par le serveur quand votre téléphone ne l'a pas fait, SOS compris."],
abo_note="Pas de renouvellement automatique. Un seul abonnement pour Roadlink et NautiLink : l'achat est rattaché au compte.",
n_kick='Application jumelle',n_h='NautiLink, Roadlink en mer',
n_p="Roadlink utilise le même serveur que NautiLink, son application sœur pour la mer : un seul compte, une seule liste d'amis et un seul abonnement pour les deux.",
n_btn='Découvrir NautiLink',
ap_kick='À propos',ap_h='Roadlink',
ap_p="Roadlink est développé par gmoulard, comme NautiLink. Le code et les documents sont visibles sur GitHub, pour information.",
uses_kick='Pour qui',uses_h='Partir à pied, à vélo, en roller, en moto…',uses_p="Roadlink sert à toutes les sorties où quelqu'un vous attend.",
uses=[('Marche et randonnée','Vos proches voient où vous êtes et savent que tout va bien, sans que vous ayez à écrire.'),('Vélo et roller','Un point toutes les 5 minutes, écran éteint ; « Tout va bien » d\'un geste au guidon.'),('Moto et route','Vitesse, cap et mode nuit en pleine page ; vos amis suivent le trajet.'),('Voyage seul','Une aventure par voyage, un book qui garde chaque étape.')],
d_kick='Télécharger',d_h='Roadlink arrive sur iPhone et sur Android',d_stores=['App Store','Google Play'],d_soon='Bientôt',
d_note="Les liens des stores seront ajoutés ici dès la publication ; l'application n'est pas encore à installer.",
t3_kick='En trois étapes',t3_h='Comment commencer',t3=['Installez Roadlink et créez votre compte, sans mot de passe si vous le souhaitez.','Choisissez vos amis et touchez « Partir ».','Touchez « Je suis rentré » : la sortie rejoint votre book.'],
faq_kick='Questions fréquentes',faq_h='Questions fréquentes',
faq=[("Roadlink remplace-t-il les secours ?","Non. En cas de danger, appelez le 112. Voir l'avertissement ci-dessous."),("Combien ça coûte ?","Partir est gratuit. L'abonnement de 15 € pour 10 ans, sans renouvellement, ajoute la conservation sans limite des photos et messages vocaux et les SMS envoyés par le serveur."),("Faut-il un compte NautiLink ?","Non. Le compte est commun aux deux applications, mais l'un n'exige pas l'autre."),("Mes amis doivent-ils installer l'application ?","Non : ils reçoivent un lien vers une page de suivi, dans leur navigateur.")],
legal_h='Avertissement, conditions et confidentialité',legal_p="Textes proposés, en cours de relecture par un juriste : ils ne sont pas encore définitifs.",
avert_h='Avertissement',avert=["Roadlink est en cours de développement : des erreurs, des retards ou des interruptions sont possibles.","Roadlink ne remplace pas les secours : en cas de danger, appelez le 112.","Vous restez seul responsable de votre sortie et de votre sécurité."],
cond_h='Conditions d\'utilisation',cond_p="Un seul compte pour Roadlink et NautiLink ; vous choisissez qui voit vos sorties et vous supprimez votre compte depuis l'application. Texte complet :",cond_l='conditions.md',
conf_h='Confidentialité',conf_p="Vos positions, notes et photos ne sont montrées qu'aux amis que vous choisissez ; vous supprimez votre compte à tout moment. Texte complet :",conf_l='confidentialite.md',
pied_lang='English version',pied_code='Code et documents',
),
'en':dict(
lang='en',root='../',autre='../',autrelang='fr',autrelib='Français',
title='Roadlink',desc="Roadlink, the free road book of your adventures: set out with peace of mind, your friends see where you are and know that all is well. Under development.",
nav=[('#pour-qui','Who for'),('#fonctions','Features'),('#comment','How it works'),('#tarifs','Pricing'),('#faq','FAQ'),('#nautilink','NautiLink'),('#a-propos','About')],
cta='Coming soon',badge='Under development',
h1=["Set out with peace of mind.","Tell your adventures."],
slogan="Roadlink, the free road book of your adventures.",
ruban1="<b>Free</b>: go out with no time limit",
ruban2="<b>Under development</b>: nothing to install yet",
decouvrir='Discover Roadlink',
strip=[('#rassurer','All is well'),('#partage','Your friends follow you'),('#moments','Moments'),('#sos','SOS and watch'),('#book','Logbook and book'),('#hors-ligne','No network')],
apercu_alt="Departure, outing in progress, tracking page and book",
apercu_note="Mock-ups: the app is under development.",
card_h="A simple app, to go out on foot, on skates, by bike or any other way",
checks=["Your friends see where you are and know that all is well","“All is well” reassures them in one tap","A photo, a note or a voice message, when you feel like it","Every outing joins your book of adventures"],
f_kick='Features',f_h='Reassure without tracking, share when you want',
f_p="Roadlink is a mobile app for setting out with peace of mind. Your friends see where you are and know that all is well. You share a moment when you feel like it, and every outing joins your book of adventures.",
feats=[('rassurer','All is well','A point is sent every 5 minutes, screen off included. “All is well” reassures your friends in one tap, with no confirmation.',''),
('partage','Your friends, your rules','One list of friends, invited by e-mail or SMS. Access to all your adventures or to just one, removed at any time.',''),
('moments','Moments','“Note”, “Photo” and “Voice” share a moment when you decide. Otherwise, the app sends nothing on your behalf.',''),
('sos','SOS and watch','A red button, a confirmation, and all your friends are alerted. If you can no longer press it, the phone asks “Are you OK?”; with no answer, your friends are alerted.','sos'),
('book','Logbook and book','The logbook records each step. The book gathers all your adventures: overall map, kilometres, duration, by year and by type of outing.',''),
('vitesse','Speed and heading','Speed in km/h and compass, full screen, with a night mode.',''),
('hors-ligne','No network','Everything is kept on the phone and sent when the network comes back.',''),
('plusieurs','Together','One shared adventure between several accounts.','')],
c_kick='How it works',c_h='A traveller on the way, friends who follow',
c_p="Anyone can be either: traveller when they set out, friend when they keep an eye on someone close.",
r1h='The traveller, on their phone',r1=["They pick a type of outing, “Stroll”, “Walk”, “Skating”, “Bike” or another, and tap “Go”.","A point is sent every 5 minutes; “All is well” reassures in one tap.","They share a moment when they feel like it; if something goes wrong, they tap “SOS”.","Back home, “I'm back”: the adventure joins their book."],
r2h='The friend, on the tracking page',r2=["They receive the departure by e-mail or SMS, with the link to the adventure.","They see simple sentences with their time, the map and the moments.","They are alerted in case of SOS, or if the traveller no longer answers.","They cannot change anything."],
i_kick='Install',i_h='Soon on iPhone and Android',
i_p="Roadlink is under development: there is nothing to install yet. The code and the specification are public on GitHub.",
i_btn='Follow the project on GitHub',
t_kick='Free',t_h='Going out is free, with no limit',
t_p="Go out as long and as often as you like, without paying. Only what costs the platform is limited without a subscription.",
gratuit='Free version',
g_list=["Outings, tracks, written notes, book and statistics, with no limit.","“All is well” and points for your friends, with no limit.","Following someone close.","Photos and voice messages kept at least 7 days, then deleted if space runs out.","SOS by e-mail, notification and your phone's SMS, always available."],
abo='Subscription',abo_prix='€15 for 10 years',abo_p='A single plan, paid once:',
a_list=["photos and voice messages kept with no time limit;","SMS sent by the server when your phone did not, SOS included."],
abo_note="No automatic renewal. One subscription for Roadlink and NautiLink: the purchase is tied to the account.",
n_kick='Sister app',n_h='NautiLink, Roadlink at sea',
n_p="Roadlink uses the same server as NautiLink, its sister app for the sea: one account, one list of friends and one subscription for both.",
n_btn='Discover NautiLink',
ap_kick='About',ap_h='Roadlink',
ap_p="Roadlink is developed by gmoulard, like NautiLink. The code and documents are visible on GitHub, for information.",
uses_kick='Who it is for',uses_h='On foot, by bike, on skates, by motorbike…',uses_p="Roadlink is for every outing where someone is waiting for you.",
uses=[('Walking and hiking','Your friends see where you are and know that all is well, without you writing a word.'),('Bike and skates','A point every 5 minutes, screen off; “All is well” in one tap on the handlebars.'),('Motorbike and road','Speed, heading and night mode full screen; your friends follow the trip.'),('Travelling alone','One adventure per trip, a book that keeps every stage.')],
d_kick='Download',d_h='Roadlink is coming to iPhone and Android',d_stores=['App Store','Google Play'],d_soon='Coming soon',
d_note="Store links will be added here as soon as the app is published; it is not ready to install yet.",
t3_kick='In three steps',t3_h='How to start',t3=['Install Roadlink and create your account, with no password if you prefer.','Choose your friends and tap “Go”.','Tap “I\'m back”: the outing joins your book.'],
faq_kick='FAQ',faq_h='Frequently asked questions',
faq=[("Does Roadlink replace emergency services?","No. In case of danger, call 112. See the warning below."),("How much does it cost?","Going out is free. The €15 subscription for 10 years, with no renewal, adds unlimited storage of photos and voice messages and SMS sent by the server."),("Do I need a NautiLink account?","No. The account is shared by both apps, but neither requires the other."),("Do my friends have to install the app?","No: they receive a link to a tracking page, in their browser.")],
legal_h='Warning, terms and privacy',legal_p="Proposed texts, being reviewed by a lawyer: they are not final yet.",
avert_h='Warning',avert=["Roadlink is under development: errors, delays or interruptions are possible.","Roadlink does not replace emergency services: in case of danger, call 112.","You remain solely responsible for your outing and your safety."],
cond_h='Terms of use',cond_p="One account for Roadlink and NautiLink; you choose who sees your outings and you delete your account from the app. Full text (in French):",cond_l='conditions.md',
conf_h='Privacy',conf_p="Your positions, notes and photos are shown only to the friends you choose; you can delete your account at any time. Full text (in French):",conf_l='confidentialite.md',
pied_lang='Version française',pied_code='Code and documents',
)}
CHK='<svg class="ico" viewBox="0 0 24 24" aria-hidden="true"><path fill-rule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm-1.3 14.3-4.2-4.2 1.4-1.4 2.8 2.8 5.9-5.9 1.4 1.4z"/></svg>'
PAYSAGE='''<svg class="paysage" viewBox="0 0 1200 260" preserveAspectRatio="none" aria-hidden="true">
<path d="M0 200 230 70 340 140 520 30 720 170 880 90 1200 210V260H0z" fill="var(--versant)"/>
<path d="M470 75 520 30 572 80 545 70 520 85 495 70z" fill="var(--blanc)"/>
<path d="M840 115 880 90 918 116 898 110 880 120 862 110z" fill="var(--blanc)"/>
<path d="M0 230C200 170 380 210 600 190S980 150 1200 200V260H0z" fill="var(--foret)"/>
<path d="M120 260C260 230 330 240 470 222S720 196 820 214 1000 230 1080 210" fill="none" stroke="var(--encre-fil)" stroke-width="11" stroke-linecap="round"/>
<path d="M120 260C260 230 330 240 470 222S720 196 820 214 1000 230 1080 210" fill="none" stroke="var(--fil)" stroke-width="6" stroke-linecap="round"/>
<circle cx="1080" cy="210" r="7" fill="var(--blanc)" stroke="var(--encre-fil)" stroke-width="3"/>
</svg>'''
def page(d):
    r=d['root']
    nav=''.join(f'<a href="{h}">{t}</a>' for h,t in d['nav'])
    strip=''.join(f'<li><a href="{h}"><span class="pastille" aria-hidden="true"></span><span>{t}</span></a></li>' for h,t in d['strip'])
    checks=''.join(f'<li>{CHK}{c}</li>' for c in d['checks'])
    feats=''.join(f'<div class="feature {c}" id="{i}"><h3>{h}</h3><p>{p}</p></div>' for i,h,p,c in d['feats'])
    stores=''.join(f'<span class="button large store" aria-disabled="true">{n} · {d["d_soon"]}</span> ' for n in d['d_stores'])
    uses=''.join(f'<div class="feature"><h3>{h}</h3><p>{p}</p></div>' for h,p in d['uses'])
    faq=''.join(f'<details><summary>{q}</summary><p>{a}</p></details>' for q,a in d['faq'])
    base='https://github.com/gmoulard/roadlink/blob/main/docs/textes/'
    ol=lambda l:''.join(f'<li>{x}</li>' for x in l)
    return f'''<!doctype html>
<html lang="{d['lang']}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>{d['title']}</title>
<meta name="description" content="{d['desc']}">
<link rel="icon" href="{r}logo-petit.svg">
<link rel="alternate" hreflang="fr" href="https://gmoulard.github.io/roadlink/">
<link rel="alternate" hreflang="en" href="https://gmoulard.github.io/roadlink/en/">
<!-- Site de présentation sur une seule page à sections, comme celui de NautiLink.
     Contenu repris des documents du dépôt (README, cahier des charges, parcours, modèle économique) ;
     la version anglaise (en/index.html) a les mêmes sections et les mêmes ancres.
     Page fabriquée par outils/site.py : modifier ce script, pas la page. -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,800&family=Figtree:wght@400;600;700&display=swap">
<link rel="stylesheet" href="{r}style.css">
</head>
<body>
<header class="topnav">
  <div class="wrap">
    <a class="brand" href="#accueil"><img src="{r}logo.svg" alt="" width="52" height="52"><span class="name">Roadlink<span class="badge">{d['badge']}</span></span></a>
    <nav aria-label="Menu">{nav}<a class="button" href="#installer">{d['cta']}</a></nav>
    <a class="langue" href="{d['autre']}" hreflang="{d['autrelang']}" lang="{d['autrelang']}">{d['autrelib']}</a>
  </div>
</header>

<section class="hero" id="accueil" aria-labelledby="titre">
  <div class="wrap">
    <h1 id="titre"><span>{d['h1'][0]}</span><span>{d['h1'][1]}</span></h1>
    <p class="slogan">{d['slogan']}</p>
    <a class="ruban" href="#tarifs">{CHK}<span>{d['ruban1']}</span></a>
    <a class="ruban" href="#installer">{CHK}<span>{d['ruban2']}</span></a>
    <p class="stores">{stores}<a class="button jaune large" href="#fonctions">{d['decouvrir']}</a></p>
  </div>
  {PAYSAGE}
</section>

<nav class="strip" aria-label="{d['f_kick']}"><ul class="wrap">{strip}</ul></nav>

<main>
  <div class="wrap cards">
    <article class="card">
      <div class="body"><h2>{d['card_h']}</h2><ul class="checks">{checks}</ul></div>
    </article>
    <figure class="card apercu"><img src="{r}apercu.png" alt="{d['apercu_alt']}" loading="lazy"><figcaption>{d['apercu_note']}</figcaption></figure>
  </div>

  <section id="pour-qui"><div class="wrap">
    <div class="head"><span class="kicker">{d['uses_kick']}</span><h2>{d['uses_h']}</h2><p class="muted">{d['uses_p']}</p></div>
    <div class="features">{uses}</div>
  </div></section>

  <section id="fonctions"><div class="wrap">
    <div class="head"><span class="kicker">{d['f_kick']}</span><h2>{d['f_h']}</h2><p class="muted">{d['f_p']}</p></div>
    <div class="features">{feats}</div>
  </div></section>

  <section id="comment"><div class="wrap">
    <div class="head"><span class="kicker">{d['c_kick']}</span><h2>{d['c_h']}</h2><p class="muted">{d['c_p']}</p></div>
    <div class="roles">
      <div class="role"><h3>{d['r1h']}</h3><ol>{ol(d['r1'])}</ol></div>
      <div class="role"><h3>{d['r2h']}</h3><ol>{ol(d['r2'])}</ol></div>
    </div>
  </div></section>

  <section id="trois"><div class="wrap">
    <div class="head"><span class="kicker">{d['t3_kick']}</span><h2>{d['t3_h']}</h2></div>
    <ol class="trois">{ol(d['t3'])}</ol>
  </div></section>

  <section id="installer"><div class="wrap">
    <div class="head"><span class="kicker">{d['d_kick']}</span><h2>{d['d_h']}</h2><p class="muted">{d['d_note']}</p></div>
    <p class="stores">{stores}</p>
    <div class="head"><span class="kicker">{d['i_kick']}</span><h2>{d['i_h']}</h2><p class="muted">{d['i_p']}</p></div>
    <p><a class="button" href="https://github.com/gmoulard/roadlink">{d['i_btn']}</a></p>
  </div></section>

  <section id="tarifs"><div class="wrap">
    <div class="head"><span class="kicker">{d['t_kick']}</span><h2>{d['t_h']}</h2><p class="muted">{d['t_p']}</p></div>
    <div class="quota">
      <div class="feature"><span class="kicker">{d['gratuit']}</span><span class="big">0 €</span><ul class="free">{ol(d['g_list'])}</ul></div>
      <div class="feature"><span class="kicker">{d['abo']}</span><span class="big">{d['abo_prix']}</span><p>{d['abo_p']}</p><ul class="free">{ol(d['a_list'])}</ul><p class="muted">{d['abo_note']}</p></div>
    </div>
  </div></section>

  <section id="nautilink"><div class="wrap">
    <div class="head"><span class="kicker">{d['n_kick']}</span><h2>{d['n_h']}</h2><p class="muted">{d['n_p']}</p></div>
    <p><a class="button" href="https://nautilink.org/">{d['n_btn']}</a></p>
  </div></section>

  <section id="faq"><div class="wrap">
    <div class="head"><span class="kicker">{d['faq_kick']}</span><h2>{d['faq_h']}</h2></div>
    {faq}
  </div></section>

  <section id="avertissement"><div class="wrap">
    <div class="head"><span class="kicker">{d['avert_h']}</span><h2>{d['legal_h']}</h2><p class="muted">{d['legal_p']}</p></div>
    <div class="roles"><div class="role"><h3>{d['avert_h']}</h3><ul>{ol(d['avert'])}</ul></div>
    <div class="role"><h3 id="conditions">{d['cond_h']}</h3><p>{d['cond_p']} <a href="{base}{d['cond_l']}">{d['cond_l']}</a></p>
    <h3 id="confidentialite">{d['conf_h']}</h3><p>{d['conf_p']} <a href="{base}{d['conf_l']}">{d['conf_l']}</a></p></div></div>
  </div></section>

  <section id="a-propos"><div class="wrap">
    <div class="head"><span class="kicker">{d['ap_kick']}</span><h2>{d['ap_h']}</h2><p class="muted">{d['ap_p']}</p></div>
  </div></section>
</main>

<footer><div class="wrap">
  <img src="{r}logo.svg" alt="" width="40" height="40">
  <p><a href="{d['autre']}" hreflang="{d['autrelang']}">{d['pied_lang']}</a> · {d['pied_code']} : <a href="https://github.com/gmoulard/roadlink">github.com/gmoulard/roadlink</a></p>
  <p class="muted">© 2026 gmoulard · Roadlink · <span class="version">V@VERSION@</span></p>
</div></footer>
</body>
</html>
'''
import os
base=sys.argv[1]
open(os.path.join(base,'index.html'),'w').write(page(T['fr']))
open(os.path.join(base,'en','index.html'),'w').write(page(T['en']))
