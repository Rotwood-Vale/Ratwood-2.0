/datum/stressevent/vice
	timer = 5 MINUTES
	stressadd = 5
	desc = list(span_boldred("I don't indulge my vice."),span_boldred("I need to sate my vice."))

// Vice-specific stress events for multiple vices support
/datum/stressevent/vice/nympho
	desc = list(span_boldred("I'm feeling randy..."),span_boldred("I need to sate my desires."))

/datum/stressevent/vice/baothamarked
	desc = list(span_boldred("My brand burns painfully..."),span_boldred("I need to sate this brand's yearning soon."))

/datum/stressevent/vice/sadist
	desc = list(span_boldred("I need to hear someone whimper."),span_boldred("I crave the suffering of others."))

/datum/stressevent/vice/masochist
	desc = list(span_boldred("I need someone to HURT me."),span_boldred("I crave the sensation of pain."))

/datum/stressevent/vice/greedy
	desc = list(span_boldred("I need more mammons..."),span_boldred("What I have is not enough!"))

/datum/stressevent/vice/alcoholic
	desc = list(span_boldred("Time for a drink."),span_boldred("I need some alcohol."))

/datum/stressevent/vice/kleptomaniac
	desc = list(span_boldred("I need to STEAL something!"),span_boldred("I'll die if I don't steal!"))

/datum/stressevent/vice/junkie
	desc = list(span_boldred("Time to get really high."),span_boldred("I need a REAL high."))

/datum/stressevent/vice/smoker
	desc = list(span_boldred("Time for a flavorful smoke."),span_boldred("I need to smoke something."))

/datum/stressevent/vice/godfearing
	desc = list(span_boldred("Time to pray to my Patron."),span_boldred("I need to visit my Patron's realm."))

/datum/stressevent/chastity_frustration
	timer = INFINITY
	stressadd = 1
	desc = span_red("This restraint is maddening.")

/datum/stressevent/chastity_flat_cramped
	timer = INFINITY
	stressadd = 1
	desc = span_red("This cage is too cramped for me.")

/datum/stressevent/miasmagas
	timer = 10 SECONDS
	stressadd = 2
	desc = span_red("Smells like death here.")

/datum/stressevent/stinky_aura
	timer = 1 MINUTES
	stressadd = 2
	desc = span_red("Something nearby reeks.")

/datum/stressevent/prominent_scent
	timer = 1 MINUTES
	stressadd = 1
	desc = span_red("There's a prominent scent in the air.")

/datum/stressevent/herald_progress_music
	timer = 2 MINUTES
	stressadd = 5
	desc = span_boldred("This music makes me feel hollow. Something is terribly wrong.")

/datum/stressevent/peckish
	timer = 10 MINUTES
	stressadd = 1
	desc = span_red("I'm peckish.")

/datum/stressevent/hungry
	timer = 10 MINUTES
	stressadd = 3
	desc = span_red("I'm hungry.")

/datum/stressevent/starving
	timer = 10 MINUTES
	stressadd = 5
	desc = span_boldred("I'm starving.")

/datum/stressevent/drym
	timer = 10 MINUTES
	stressadd = 1
	desc = span_red("I'm a little thirsty.")

/datum/stressevent/thirst
	timer = 10 MINUTES
	stressadd = 3
	desc = span_red("I'm thirsty.")

/datum/stressevent/parched
	timer = 10 MINUTES
	stressadd = 5
	desc = span_boldred("I'm going to die of thirst.")

/datum/stressevent/dismembered
	timer = 40 MINUTES
	stressadd = 5
	desc = span_boldred("I've lost a limb.")

/datum/stressevent/dwarfshaved
	timer = 40 MINUTES
	stressadd = 6
	desc = span_boldred("I'd rather cut my own throat than my beard.")

/datum/stressevent/viewdismember
	timer = 15 MINUTES
	max_stacks = 5
	stressadd = 2
	stressadd_per_extra_stack = 2
	desc = span_red("I watched people get butchered.")

/datum/stressevent/fviewdismember
	timer = 1 MINUTES
	max_stacks = 10
	stressadd = 1
	stressadd_per_extra_stack = 1
	desc = span_red("I saw something horrible!")

/datum/stressevent/viewgib
	timer = 5 MINUTES
	stressadd = 2
	desc = span_red("I saw something ghastly.")

/datum/stressevent/guillotinefail
	timer = 5 MINUTES
	stressadd = 3
	desc = span_red("This execution sucks!")

/datum/stressevent/guillotineexecutorfail
	timer = 15 MINUTES
	stressadd = 5
	desc = span_boldred("I have failed guillotine execution! What a shame!")

/datum/stressevent/bleeding
	timer = 2 MINUTES
	stressadd = 2
	desc = list(span_red("I think I'm bleeding."),span_red("I'm bleeding."))

/datum/stressevent/bleeding/can_apply(mob/living/user)
	if(user.has_flaw(/datum/charflaw/addiction/masochist))
		return FALSE
	return TRUE

/datum/stressevent/painmax
	timer = 1 MINUTES
	stressadd = 2
	desc = span_red("THE PAIN!")

/datum/stressevent/painmax/can_apply(mob/living/user)
	if(user.has_flaw(/datum/charflaw/addiction/masochist))
		return FALSE
	return TRUE

/datum/stressevent/triumph_noise
	timer = 10 MINUTES
	stressadd = 3
	desc = span_red("The memory of my triumph turns to rot!")

/datum/stressevent/freakout
	timer = 15 SECONDS
	stressadd = 2
	desc = span_red("I'm panicking!")

/datum/stressevent/weak_heart_faint
	timer = 5 MINUTES
	stressadd = 2
	desc = span_red("My heart nearly gave out.")

/datum/stressevent/bloodrain
	timer = 1 MINUTES
	stressadd = 4
	desc = span_red("It's raining blood! I'm covered in it!")

/datum/stressevent/felldown
	timer = 1 MINUTES
	stressadd = 1
	desc = span_red("I fell. I'm a fool.")

/datum/stressevent/burntmeal
	timer = 2 MINUTES
	stressadd = 2
	desc = span_red("YUCK!")

/datum/stressevent/rotfood
	timer = 2 MINUTES
	stressadd = 4
	desc = span_red("YUCK!")

/datum/stressevent/psycurse
	timer = 5 MINUTES
	stressadd = 5
	desc = span_boldred("Oh no! I've received divine punishment!")

/datum/stressevent/treefather_loss
	timer = 10 MINUTES
	stressadd = 5
	desc = span_boldred("The Treefather cries out in grief. A sacred tree has fallen.")

/datum/stressevent/virginchurch
	timer = INFINITY
	stressadd = 10
	desc = span_boldred("I have broken my oath of chastity to The Gods!")

/datum/stressevent/badmeal
	timer = 3 MINUTES
	stressadd = 2
	desc = span_red("It tastes VILE!")

/datum/stressevent/vomit
	timer = 3 MINUTES
	stressadd = 2
	max_stacks = 3
	stressadd_per_extra_stack = 2
	desc = span_red("I puked!")

/datum/stressevent/vomitself
	timer = 3 MINUTES
	stressadd = 2
	max_stacks = 3
	stressadd_per_extra_stack = 2
	desc = span_red("I puked on myself!")

/datum/stressevent/vomitother
	timer = 3 MINUTES
	stressadd = 3
	max_stacks = 3
	stressadd_per_extra_stack = 3
	desc = span_red("I have someone's puke on myself!")

/datum/stressevent/vomitedonother
	timer = 3 MINUTES
	stressadd = 2
	max_stacks = 3
	stressadd_per_extra_stack = 2
	desc = span_red("I puked on someone!")

/datum/stressevent/cumbad
	timer = 5 MINUTES
	stressadd = 5
	desc = span_boldred("I was violated.")

/datum/stressevent/cumcorpse
	timer = 1 MINUTES
	stressadd = 10
	desc = span_boldred("What have I done?")

/datum/stressevent/shunned_race
	timer = 1 MINUTES
	stressadd = 1
	desc = span_red("Better stay away.")

/datum/stressevent/shunned_race_xenophobic
	timer = 2 MINUTES
	stressadd = 5
	desc = span_red("Better stay away.")

/datum/stressevent/gnoll_examine
	timer = 1 MINUTES
	stressadd = 2
	desc = span_red("Gods above... a Gnoll!!")

/datum/stressevent/paracrowd
	timer = 15 SECONDS
	stressadd = 2
	desc = span_red("There are too many people who don't look like me here.")

/datum/stressevent/parablood
	timer = 15 SECONDS
	stressadd = 3
	desc = span_red("There is so much blood here... It's like a battlefield!")

/datum/stressevent/parastr
	timer = 2 MINUTES
	stressadd = 2
	desc = span_red("That beast is stronger... And might easily kill me!")

/datum/stressevent/paratalk
	timer = 2 MINUTES
	stressadd = 2
	desc = span_red("They are plotting against me in evil tongues...")

/datum/stressevent/crowd
	timer = 2 MINUTES
	stressadd = 2
	desc = "<span class='red'>Why is everyone here...? Are they trying to kill me?!</span>"

/datum/stressevent/nopeople
	timer = 2 MINUTES
	stressadd = 2
	desc = "<span class='red'>Where did everyone go? Did something happen?!</span>"

/datum/stressevent/sundercritted
	stressadd = 5 //Its literally killing you, sire.
	desc = span_boldred("I CAN FEEL MY SOUL TEARING APART FROM BLESSED FLAMES, I NEED TO GET AWAY!")

/datum/stressevent/jesterphobia
	timer = 4 MINUTES
	stressadd = 5
	desc = span_boldred("No! Get the Jester away from me!")

/datum/stressevent/coldhead
	timer = 60 SECONDS
	stressadd = 1
	desc = span_red("My head is cold and ugly.")

/datum/stressevent/sleepytime
	timer = 40 MINUTES
	stressadd = 2
	desc = span_red("I'm tired.")

/datum/stressevent/sleepytimet2
	timer = 40 MINUTES
	stressadd = 3
	desc = span_red("I'm REALLY tired.")

/datum/stressevent/sleepytimet3
	timer = 40 MINUTES
	stressadd = 4
	desc = span_boldred("I'm RIDICULOUSLY tired.")
	
/datum/stressevent/tortured
	stressadd = 3
	max_stacks = 5
	stressadd_per_extra_stack = 2
	desc = span_boldred("I'm broken.")
	timer = 60 SECONDS

/datum/stressevent/confessed
	stressadd = 3
	desc = span_red("I've confessed to sin.")
	timer = 15 MINUTES

/datum/stressevent/confessedgood
	stressadd = 1
	desc = span_red("I've confessed to sin, it feels good.")
	timer = 15 MINUTES

/datum/stressevent/saw_wonder
	stressadd = 4
	desc = span_boldred("<B>I have seen something nightmarish, and I fear for my life!</B>")
	timer = INFINITY

/datum/stressevent/maniac_woke_up
	stressadd = 10
	desc = span_boldred("No... I want to go back...")
	timer = INFINITY

/datum/stressevent/drankrat
	stressadd = 1
	desc = span_red("I drank from a lesser creature.")
	timer = 1 MINUTES

/datum/stressevent/lowvampire
	stressadd = 1
	desc = span_red("I'm dead... what comes next?")

/datum/stressevent/oziumoff
	stressadd = 10
	desc = span_blue("I need another hit.")
	timer = 1 MINUTES

/datum/stressevent/puzzle_fail
	stressadd = 1
	desc = list(span_red("I wasted my time on that foolish box."),span_red("Damned jester-box."))
	timer = 5 MINUTES

/datum/stressevent/bowedasnoble
	stressadd = 5
	desc = list(span_boldred("I bowed to a lesser as a noble! How humiliating!"), span_boldred("I bowed my head to a lesser! The shame!"))
	timer = 10 MINUTES

/datum/stressevent/bowedasnoble/can_apply(mob/living/user)
	return HAS_TRAIT(user, TRAIT_NOBLE)

/datum/stressevent/noble_impoverished_food
	stressadd = 2
	desc = span_boldred("This is disgusting. How can anyone eat this?")
	timer = 10 MINUTES

/datum/stressevent/noble_desperate
	stressadd = 6
	desc = span_boldred("What level of desperation have I fallen to?")
	timer = 60 MINUTES

/datum/stressevent/noble_bland_food
	stressadd = 1
	desc = span_red("This fare is really beneath me. I deserve better than this...")
	timer = 5 MINUTES

/datum/stressevent/tortured/on_apply(mob/living/user)
	. = ..()
	if(user.client)
		record_round_statistic(STATS_TORTURES)

/datum/stressevent/noble_bad_manners
	stressadd = 1
	desc = span_red("I should've used a spoon...")
	timer = 5 MINUTES

/datum/stressevent/noble_ate_without_table
	stressadd = 1
	desc = span_red("Eating such a meal without a table? Churlish.")
	timer = 2 MINUTES

/datum/stressevent/graggar_culling_unfinished
	stressadd = 1
	desc = span_red("I must eat my opponent's heart before he eats MINE!")
	timer = INFINITY

/datum/stressevent/soulchurnerhorror
	timer = 10 SECONDS
	stressadd = 50
	desc = span_red("The horrid wails of the dead call for relief! WHAT HAVE I DONE?!")

/datum/stressevent/soulchurner
	timer = 1 MINUTES
	stressadd = 30
	desc = span_red("The horrid wails of the dead call for relief!")

/datum/stressevent/soulchurnerpsydon
	timer = 1 MINUTES
	stressadd = 1
	desc = span_red("The horrid wails of the dead call for relief! I can ENDURE such calls...")

/datum/stressevent/sewertouched
	timer = 5 MINUTES
	stressadd = 2
	desc = span_red("Putrid stinking water!")

/datum/stressevent/unseemly
	stressadd = 3
	desc = span_red("Their face is unbearable!")
	timer = 3 MINUTES

/datum/stressevent/unseemly_made_love
	stressadd = 3
	desc = span_red("That ugly fiend... Touched me!")
	timer = 30 MINUTES

/datum/stressevent/unseemly_made_love/beautiful
	desc = span_red("That ugly thing... RUINED me!")
	timer = 45 MINUTES

/datum/stressevent/leprosy
	stressadd = 1
	desc = span_red("A disgusting leper. Better keep my distance.")
	timer = 3 MINUTES

/datum/stressevent/uncanny
	stressadd = 2
	desc = span_red("Their face is... wrong!")
	timer = 3 MINUTES

/datum/stressevent/syoncalamity
	stressadd = 15
	desc = span_boldred("By Psydon, the great comet's shard is no more! What will we do now!?")
	timer = 15 MINUTES

/datum/stressevent/hithead
	timer = 2 MINUTES
	stressadd = 2
	desc = span_red("Oww, my head...")

/datum/stressevent/psycurse
	stressadd = 3
	desc = span_boldred("Oh no! I've received divine punishment!")
	timer = INFINITY

/datum/stressevent/excommunicated
	stressadd = 10
	desc = span_boldred("The Ten have forsaken me!")
	timer = INFINITY

/datum/stressevent/apostasy
	stressadd = 15
	desc = span_boldred("I have been decreed an apostate! My connection to the Divine is SEVERED!")
	timer = INFINITY

/datum/stressevent/heretic_on_sermon
	stressadd = 5
	desc = span_red("My PATRON is NOT PROUD of ME!")
	timer = 20 MINUTES

/datum/stressevent/riddle_munch
	stressadd = 10
	desc = span_boldred("Perhaps I shouldn't have done that...")
	timer = 12 MINUTES
/datum/stressevent/lostchampion
	stressadd = 8
	desc = span_red("I feel I have lost my champion! Oh, my stricken heart!")
	timer = 25 MINUTES

/datum/stressevent/lostward
	stressadd = 8
	desc = span_red("I have failed my ward! My ribbon fades in color!")
	timer = 25 MINUTES

/// Permanent, for a champion whose ward died.
/datum/stressevent/ward_died
	stressadd = 10
	desc = span_boldred("My ward is dead. I swore to protect them, and I failed.")
	timer = INFINITY

/// Replaces ward_died once the ward is revived.
/datum/stressevent/ward_revived
	stressadd = 5
	desc = span_red("My ward lives, no thanks to me. I cannot fail again.")
	timer = INFINITY


/datum/stressevent/necrarevive
	stressadd = 15
	desc = span_boldred("SO CLOSE TO BEING GRASPED, SO COLD!")
	timer = 15 MINUTES

/datum/stressevent/blessed_weapon
	stressadd = -3
	timer = INFINITY
	desc = span_green("I'm wielding a BLESSED weapon!")

/datum/stressevent/naledimasklost
	stressadd = 3
	desc = span_boldred("The mask! Anyone here could be a djinn. I'm exposed.")
	timer = INFINITY

/datum/stressevent/shamanhoodlost
	stressadd = 3
	desc = span_boldred("The hood! My faith wavers without it. I feel ashamed.")
	timer = INFINITY

/datum/stressevent/headless
	stressadd = 3
	desc = span_red("Where is their head? What is that flame?!")
	timer = 5 MINUTES

/datum/stressevent/hunted // When a hunted character sees someone in a mask
	timer = 2 MINUTES
	stressadd = 3
	desc = span_boldred("I can't see their face! Have they found me!")

/datum/stressevent/profane // When a non-assassin touches a profane dagger
	timer = 3 MINUTES
	stressadd = 4
	desc = span_boldred("I hear the voices of the damned from this cursed blade!")

/datum/stressevent/fermented_crab_bad
	stressadd = 2
	desc = span_red("That fermented crab was truly rancid, abhorrent and disgusting.")
	timer = 3 MINUTES

/datum/stressevent/dimwitted
	timer = 10 MINUTES
	stressadd = -4
	desc = span_green("Everything is nice and simple...")

/datum/stressevent/feebleminded
	timer = 10 MINUTES
	stressadd = -10
	desc = span_green("Heeh...")

/datum/stressevent/arcane_high
	timer = 10 MINUTES
	stressadd = -2
	desc = span_green("Since my magical accident, everything just seems so funny!")

/datum/stressevent/oath_ring_lost
	stressadd = 2
	desc = span_boldred("The proof of my oath! It's been stolen!")
	timer = INFINITY

// this generally only happens if you're below 10 FOR, this is a little nudge to work on your luck stat
/datum/stressevent/xylixian_pity
	timer = 5 MINUTES
	stressadd = 1
	desc = span_red("Xylix took pity upon me and saved me from the consequences of bad luck. I must do better!")

// Prestidigitation water bolt stress events — triggered by being a cat and splashed in the face
/datum/stressevent/water_splashed_cat
	timer = 30 SECONDS
	stressadd = 2
	desc = span_red("Mrowl! My fur and face is completely drenched. What a humiliating experience.")

/datum/stressevent/water_splashed_noble
	timer = 30 SECONDS
	stressadd = 2
	desc = span_red("The nerve! Water in my face? This indignity is intolerable.")

/datum/stressevent/water_splashed_noble_cat
	timer = 30 SECONDS
	stressadd = 4
	desc = span_boldred("My fur and face is drenched! Not only is this humiliating, but a slight to my noble status!")

/datum/stressevent/stinky_contact
	timer = 15 MINUTES
	stressadd = 2
	desc = span_red("Ugh! That foul stench is all over me! I need to wash it off or wait it out.")

// Indebted charflaw: missed the daily debt payment.
/datum/stressevent/debt
	timer = 25 MINUTES
	stressadd = 3
	desc = span_red("I couldn't pay my debts in time.")

/datum/stressevent/archivist_shushed
	timer = 1 MINUTES
	stressadd = 4
	desc = span_red("I was shushed by the archivist!")

/datum/stressevent/sunlit
	timer = 1 MINUTES
	stressadd = 2
	desc = span_red("IT'S TOO BRIGHT!")

/datum/stressevent/prejudice
	timer = 2 MINUTES
	stressadd = 2

/datum/stressevent/prejudice/otava
	desc = span_red("There's too many Otavans around here!")

/datum/stressevent/prejudice/grenzelhoft
	desc = span_red("There's too many Grenzels around here!")

/datum/stressevent/prejudice/kazengun
	desc = span_red("Who invited Kazengunites to Ferentia?")

/datum/stressevent/prejudice/avar
	desc = span_red("Aavnics are always so dour, so mirthless.")

/datum/stressevent/prejudice/gronn
	desc = span_red("I just saw a Gronnite! How uncivilized!")

/datum/stressevent/prejudice/underdark
	desc = span_red("That underdweller should be underground, where it belongs.")

// this generally only happens if you're below 10 FOR, this is a little nudge to work on your luck stat

/datum/stressevent/remorse
	timer = 5 MINUTES
	stressadd = 3
	desc = list(span_artery("I struck someone who never meant me harm."), span_artery("I can't stop thinking about the blow I dealt to someone defenseless."), span_artery("My conscience weighs heavily after attacking one who refused violence."), span_artery("I regret raising my hand against someone who would never have raised theirs against me."), span_artery("The look of fear instead of hatred lingers in my thoughts."), span_artery("I feel ashamed for harming someone who chose peace."), span_artery("I could have walked away. Instead, I chose violence."), span_artery("The guilt of attacking a helpless soul gnaws at me."), span_artery("I keep replaying the moment I struck someone who would not fight back."), span_artery("My heart grows heavier with every thought of the defenseless person I attacked."))

/datum/stressevent/remorse_evil
	timer = 5 MINUTES
	stressadd = 1
	desc = list(span_artery("Even I found no satisfaction in striking someone so meek."), span_artery("They denied me the thrill of a real fight."), span_artery("Their refusal to resist leaves a bitter taste."), span_artery("There was no struggle... only acceptance. That's insane."), span_artery("I expected fear, hatred, anything... but not acceptance."), span_artery("A defenseless victim is hardly worth remembering, yet the thought lingers."), span_artery("Why won't the image of their helplessness leave my mind?"))
