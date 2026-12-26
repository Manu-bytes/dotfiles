#!/usr/bin/env bash
# Rofi emoji picker
# Select emoji from embedded database via rofi and copy to clipboard.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: RofiEmoji.sh

set -euo pipefail

# --- Configuration ---
ROFI_CONFIG="${HOME}/.config/rofi/config-emoji.rasi"

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Extract emoji data from this script and pipe to rofi ---
sed '1,/^# # DATA # #$/d' "$0" | \
    rofi -i -dmenu -config "$ROFI_CONFIG" | \
    awk -F'\t' '{print $1}' | \
    tr -d '\n' | \
    wl-copy 2>/dev/null

exit 0

# # DATA # #
😀	face	grinning face
😃	face	with big eyes
😄	face	with smiling eyes
😁	beaming face	beaming face with smiling eyes
😆	squinting face	grinning squinting face
😅	face with sweat	grinning face with sweat
🤣	on the floor laughing	rolling on the floor laughing
😂	with tears of joy	face with tears of joy
🙂	slightly smiling face	smile
🙃	upside-down face	inversion
😉	winking face	wink
😊	face with smiling eyes	blush
😇	face with halo	angel innocent
🥰	face with hearts	adore crush
😍	face with heart-eyes	love smile
🤩	star-struck	face star
😘	blowing a kiss	face kiss
😗	kissing face	kiss
😚	face with closed eyes	kiss closed
😙	face with smiling eyes	kiss smile
🥲	face with tear	grateful proud
😋	savoring food	delicious yum
😛	with tongue	tongue
😜	winking face with tongue	eye joke
🤪	zany face	eye goofy
😝	squinting face with tongue	taste
🤑	money-mouth face	money
🤗	face with open hands	hug smiling
🤭	with hand over mouth	whoops embarrassed
🫢	with open eyes and hand over mouth	amazement awe
🫣	with peeking eye	captivated peep
🤫	shushing face	quiet shush
🤔	thinking face	think
🫡	saluting face	OK salute
🤐	zipper-mouth face	zip mouth
🤨	face with raised eyebrow	distrust skeptic
😐	deadpan face	meh neutral
😑	expressionless face	unexpressive
😶	face without mouth	quiet silent
🫥	dotted line face	depressed disappear
😏	smirking face	smile smirk
😒	unamused face	unhappy
🙄	face with rolling eyes	eyeroll
😬	grimacing face	grimace
🤥	face	lie Pinocchio
🫨	shaking face	earthquake shock
😌	relieved face	calm
😔	dejected face	pensive
😪	sleepy face	sleep good night
🤤	drooling face	drool
😴	sleeping face	sleep ZZZ ZZZ
😷	face with medical mask	cold doctor sick
🤒	face with thermometer	ill sick
🤕	face with head-bandage	bandage hurt injury
🤢	nauseated face	vomit sick
🤮	vomiting face	puke sick
🤧	sneezing face	bless you gesundheit
🥵	hot face	heat sweating
🥶	cold face	freezing frostbite
🥴	woozy face	dizzy intoxicated
😵	face with crossed-out eyes	dead knocked out
😵‍💫	face with spiral eyes	dizzy hypnotized
🤯	exploding head	mind blown shocked
🤠	cowboy face	hat cowgirl
🥳	partying face	celebration hat party
🥸	disguised face	glasses incognito
😎	face with sunglasses	bright cool sun
🤓	nerd face	geek
🧐	face with monocle	stuffy
😕	confused face	meh
🫤	face with diagonal mouth	skeptical unsure
😟	worried face	concern
🙁	frowning face	slightly frowning
😮	face with open mouth	sympathy
😯	hushed face	stunned surprised
😲	astonished face	shocked totally
😳	dazed face	flushed
🥺	begging face	pleading puppy eyes
🥹	face holding back tears	angry proud resist
😦	frowning face with open mouth	frown mouth
😧	anguished face	anguish
😨	fearful face	fear scared
😰	anxious face with sweat	cold rushed
😥	sad but relieved face	disappointed whew
😢	crying face	cry sad tear
😭	crying face	loudly crying sad sob
😱	face screaming in fear	fear munch scream Munch
😖	confounded face	confound
😣	persevering face	persevere
😞	disappointed face	disappoint
😓	downcast face with sweat	cold sweat
😩	tired face	weary
😫	tired face	exhaust
🥱	yawning face	bored tired yawn
😤	face with steam from nose	triumph won angry frustration
😡	pouting face	angry enraged mad red
😠	angry face	anger mad
🤬	face with symbols on mouth	swearing
😈	smiling face with horns	devil fairy tale fantasy horns
👿	angry face with horns	demon devil imp
💀	skull	death face monster
☠️	skull and crossbones	crossbones death monster
💩	pile of poo	dung face monster poop
🤡	clown face	clown
👹	ogre	creature fairy tale fantasy monster
👺	goblin	creature fairy tale fantasy monster
👻	ghost	creature fairy tale fantasy monster
👽	alien	creature extraterrestrial face ufo ET UFO
👾	alien monster	creature extraterrestrial face ufo ET UFO
🤖	robot	face monster robot
😺	grinning cat	cat face grinning mouth open smile
😸	grinning cat with smiling eyes	cat eye face grin smile
😹	cat with tears of joy	cat face joy tear
😻	smiling cat with heart-eyes	cat eye face heart love smile
😼	cat with wry smile	cat face ironic smile wry
😽	kissing cat	cat eye face kiss
🙀	weary cat	cat face oh surprised weary
😿	crying cat	cat face cry sad tear
😾	pouting cat	cat face pouting
🙈	see-no-evil monkey	evil face forbidden monkey see
🙉	hear-no-evil monkey	evil face forbidden hear monkey
🙊	speak-no-evil monkey	evil face forbidden monkey speak
💌	love letter	heart letter love mail
💘	heart with arrow	arrow cupid
💝	heart with ribbon	ribbon valentine
💖	sparkling heart	excited sparkle
💗	growing heart	excited growing nervous pulse
💓	beating heart	beating heartbeat pulsating
💞	revolving hearts	revolving
💕	two hearts	love
💟	heart decoration	heart decoration
❣️	heart exclamation	exclamation mark punctuation
💔	broken heart	break broken
❤️‍🔥	heart on fire	burn love lust sacred heart
❤️‍🩹	mending heart	healthier improving recovering
❤️	red heart	heart
🩷	pink heart	cute like love
🧡	orange heart	orange
💛	yellow heart	yellow
💚	green heart	green
💙	blue heart	blue
🩵	light blue heart	cyan teal
💜	purple heart	purple
🤎	brown heart	brown
🖤	black heart	evil wicked
🩶	gray heart	silver slate
🤍	white heart	heart
💋	kiss mark	kiss lips
💯	hundred points	100 full hundred score
💢	anger symbol	angry comic mad
💥	collision	boom comic
💫	dizzy star	comic dizzy star
💦	sweat droplets	comic splashing sweat
💨	dashing away	comic dash running
🕳️	hole	hole
💬	speech balloon	balloon bubble comic dialog speech dialogue
👁️‍🗨️	eye in speech bubble	witness
🗨️	left speech balloon	balloon bubble dialog speech dialogue
🗯️	right anger bubble	angry balloon bubble mad
💭	thought balloon	balloon bubble comic thought
💤	zzz	comic sleep ZZZ
👋	waving hand	hand wave
🤚	back of hand	backhand raised
🖐️	hand with fingers splayed	finger splayed
✋	raised hand	hand high 5 high five
🖖	vulcan salute	finger hand spock vulcan Vulcan Spock
🫱	rightwards hand	right rightward
🫲	leftwards hand	left leftward
🫳	palm down hand	dismiss drop shoo
🫴	palm up hand	beckon catch come offer
🫷	leftwards pushing hand	high five leftward push refuse stop wait
🫸	rightwards pushing hand	high five push refuse rightward stop wait
👌	OK hand	hand OK perfect
🤌	pinched fingers	fingers hand gesture interrogation sarcastic
🤏	pinching hand	small amount
✌️	victory hand	hand v victory
🤞	crossed fingers	cross luck good luck
🫰	hand with index finger and thumb crossed	expensive heart love money snap
🤟	love-you gesture	hand ILY love you
🤘	sign of the horns	finger hand horns rock-on rock on
🤙	call me hand	call hang loose Shaka
👈	backhand index pointing left	backhand finger hand index point
👉	backhand index pointing right	backhand finger hand index point
👆	backhand index pointing up	backhand finger hand point up
🖕	middle finger	finger hand
👇	backhand index pointing down	backhand finger hand point down
☝️	index pointing up	finger hand index point up
🫵	index pointing at the viewer	point you
👍	thumbs up	hand thumb up +1
👎	thumbs down	hand thumb down -1
✊	raised fist	clenched fist hand punch
👊	oncoming fist	clenched fist hand punch
🤛	left-facing fist	leftwards
🤜	right-facing fist	rightwards
👏	clapping hands	clap hand
🙌	raising hands	celebration gesture hooray woo hoo yay
🫶	heart hands	love
👐	open hands	hand open
🤲	palms up together	prayer
🤝	handshake	agreement meeting shake
🙏	folded hands	ask high 5 high five please pray thanks thanks
✍️	writing hand	hand write
💅	nail polish	beauty cosmetics glittery nails
🤳	selfie	camera phone
💪	bicep	muscle flex bicep arm strong
🦾	mechanical arm	accessibility assistive
🖖	vulcan salute	finger hand spock vulcan Vulcan Spock
🙏	folded hands	ask high 5 high five please pray thanks thanks
👂	ear	hear sound
🦻	ear with hearing aid	accessibility assistive hearing
👃	nose	smell
🧠	brain	smart intelligent
🫀	anatomical heart	heartbeat vital
🦷	tooth	dentist teeth
🦴	bone	skeleton
👀	eyes	look see watch
👁️	eye	see look watch
👅	tongue	taste lick
👄	mouth	lips kiss
🫦	biting lip	anxious flirting nervous worried
👶	baby	child kid infant
🧒	child	kid young
👦	boy	child kid male
👧	girl	child kid female
🧑	person	adult human
👱	person blond hair	blond blonde
👨	man	male guy father dad
🧔	person beard	beard man
👩	woman	female girl mother mom
🧓	person aging	elderly older senior
👴	older man	elderly grandpa grandpa grandfather
👵	older woman	elderly grandma grandmother
🙍	person frowning	sad unhappy
🙎	person pouting	annoyed frustrated
🙅	person gesturing NO	disallow forbidden no stop
🙆	person gesturing OK	agree hurray yes
💁	person tipping hand	sarcasm help information
🙋	person raising hand	happy one pick me
🧏	deaf person	accessibility hearing
🙇	person bowing	respect thankful sorry
🤦	person facepalming	disbelief exasperation
🤷	person shrugging	doubt ignorance indifference
👮	police officer	cop officer
🕵️	detective	spy sleuth
💂	guard	soldier
🥷	ninj assassin fighter
👷	construction worker	build hard hat
🫅	person with crown	royalty king queen
🤴	prince	royalty
👸	princess	royalty fairy tale fantasy
👳	person wearing turban	East African Maasai
👲	person with skullcap	Mandarin Chinese
🧕	woman with headscarf	Hijab Muslim hijab
🤵	person in tuxedo	groom groomman formal
👰	person with veil	wedding bride
🤰	pregnant woman	baby belly
🫃	pregnant man	baby belly
🫄	pregnant person	baby belly
🤱	breast-feeding	baby feeding milk
👼	baby angel	fairy tale fantasy halo innocence
🎅	Santa Claus	Christmas christmas motherfucker
🤶	Mrs. Claus	Christmas christmas
🦸	superhero	fairy tale fantasy good hero
🦹	supervillain	fairy tale fantasy bad evil villain
🧙	mage	fairy tale fantasy sorcerer wizard wizardess
🧚	fairy	fairy tale fantasy pixie
🧛	vampire	fairy tale fantasy Dracula dracula blood
🧜	merperson	fairy tale fantasy mermaid merman
🧝	elf	fairy tale fantasy hobbit LOTR
🧞	genie	fairy tale fantasy djinn djinni
🧟	zombie	fairy tale fantasy undead walking dead
🧌	troll	fairy tale fantasy folklore
👹	ogre	creature fairy tale fantasy monster
👺	goblin	creature fairy tale fantasy monster
👻	ghost	creature fairy tale fantasy monster
👽	alien	creature extraterrestrial face ufo ET UFO
👾	alien monster	creature extraterrestrial face ufo ET UFO
👿	imp	angry face with horns demon devil
💀	skull	death face monster
☠️	skull and crossbones	crossbones death monster
💩	pile of poo	dung face monster poop
🤡	clown face	clown
👹	ogre	creature fairy tale fantasy monster
👺	goblin	creature fairy tale fantasy monster
👻	ghost	creature fairy tale fantasy monster
👽	alien	creature extraterrestrial face ufo ET UFO
👾	alien monster	creature extraterrestrial face ufo ET UFO
🤖	robot	face monster robot
😺	grinning cat	cat face grinning mouth open smile
😸	grinning cat with smiling eyes	cat eye face grin smile
😹	cat with tears of joy	cat face joy tear
😻	smiling cat with heart-eyes	cat eye face heart love smile
😼	cat with wry smile	cat face ironic smile wry
😽	kissing cat	cat eye face kiss
🙀	weary cat	cat face oh surprised weary
😿	crying cat	cat face cry sad tear
😾	pouting cat	cat face pouting
🙈	see-no-evil monkey	evil face forbidden monkey see
🙉	hear-no-evil monkey	evil face forbidden hear monkey
🙊	speak-no-evil monkey	evil face forbidden monkey speak
💌	love letter	heart letter love mail
💘	heart with arrow	arrow cupid
💝	heart with ribbon	ribbon valentine
💖	sparkling heart	excited sparkle
💗	growing heart	excited growing nervous pulse
💓	beating heart	beating heartbeat pulsating
💞	revolving hearts	revolving
💕	two hearts	love
💟	heart decoration	heart decoration
❣️	heart exclamation	exclamation mark punctuation
💔	broken heart	break broken
❤️‍🔥	heart on fire	burn love lust sacred heart
❤️‍🩹	mending heart	healthier improving recovering
❤️	red heart	heart
🩷	pink heart	cute like love
🧡	orange heart	orange
💛	yellow heart	yellow
💚	green heart	green
💙	blue heart	blue
🩵	light blue heart	cyan teal
💜	purple heart	purple
🤎	brown heart	brown
🖤	black heart	evil wicked
🩶	gray heart	silver slate
🤍	white heart	heart
💋	kiss mark	kiss lips
💯	hundred points	100 full hundred score
💢	anger symbol	angry comic mad
💥	collision	boom comic
💫	dizzy star	comic dizzy star
💦	sweat droplets	comic splashing sweat
💨	dashing away	comic dash running
🕳️	hole	hole
💬	speech balloon	balloon bubble comic dialog speech dialogue
👁️‍🗨️	eye in speech bubble	witness
🗨️	left speech balloon	balloon bubble dialog speech dialogue
🗯️	right anger bubble	angry balloon bubble mad
💭	thought balloon	balloon bubble comic thought
💤	zzz	comic sleep ZZZ
