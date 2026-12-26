//Every role is loaded here for the sake of modularity. We do this by section.
//Why? Because it's kept light. And some places value that.
//If you've complaints, undo this and just shove them into their respective locations.
//I'll hate you, though. - Carl
//Mostly, this is automated. Stipend, bank notice, setup, etc.
//What's not automated is below, as an example.
/*
/datum/job/roguetown/orthodoxist
	//You may set this to FALSE, in which case it'll just go 'you answer to none'.
	supervisors = "EXAMPLE IDIOT #1 | EXAMPLE IDIOT #2 <br> \
	EXAMPLE IDIOT #3 | EXAMPLE IDIOT #4"

	//Fear of change is here for an example. It just gives a blurb about how the role is subject to change if TRUE.
	fear_of_change = FALSE
	//RP description toggle is here for an example. If TRUE, will allow rp_desc to replace the role's description text on spawn.
	rp_desc_toggle = FALSE

	//See above. This is just for fluff descriptions, if you'd something unique to write about the role.
	rp_desc = "I am a flesh automaton. Why do I yet lyve?"

	rp_enforce = "You are <FONT color='green'>expected</font> to: <br> \
				- Do evil stuff... <br> \
				- Live. Laugh. Love. <br> \
				- Discover yourself."

	rp_forbid = "You are <FONT color='red'>discouraged</font> from: <br> \
				- Being a real humen being. <br> \
				- Finding ways to make lyfe not miserable. <br> \
				- Doing your job."
*/
//You should be good to go! The above format is how I'd done things elsewhere, and I'd encourage you to follow it.
