/*
This is the standing file for tutorial text and onboarding with roles.
If you've any questions, direct them to Carl.
Or whatever project lead you're under. - Carl (Who'da thought.)

This is pulled from one of my older projects, brought up to date for PM.
Further brought up to date for Surrealis, after talking with the lads.
Further-FURTHER side-dated by bringing it to RW, at the request of a few folks.
And by up to date, I mean I gutted the narrative stuff meant for elsewhere.
Added the narrative desc change to replace the horrible stuff cut out.
Which also means it's MUCH smaller and more focused. Raaaa.
*/
//We load the edits here so it's kept modular.
//Can only keep it so modular, though. As we have to ref it elsewhere.
/datum/job
	//This is if we want to set an entirely new fluff description for the role. Set the rp_desc_toggle to TRUE.
	var/rp_desc = ""
	//As above. Set to true for a custom description on spawn.
	var/rp_desc_toggle = FALSE

	//For things that faction enforces or otherwise encourages heavily. IE: Encouraged/Enforced, on desc.
	var/rp_enforce = ""
	//For things that the faction forbids or otherwise discourages heavily. IE: Discouraged/Forbidden, on desc.
	var/rp_forbid = ""

	//Is this class liable to change to an extreme degree at some point in the near future?
	var/fear_of_change = FALSE

//Actual stuff here. Not clean, I know, but, still...
/datum/job/proc/ShowJobStuff(mob/M)
	var/list/dat = list("")

	if(fear_of_change)
		dat += "\n<br><b>- - - - - -</b><br>"
		dat += "<b><FONT color='red'>IMPORTANT</font></b><br>\
		<FONT color='grey'>This class is soon to be the subject of extensive changes. <br>\
		Check your loadout and see that it's to your liking. \
		If anything appears amiss, you're welcome to far-travel. <br>\
		We're always looking for feedback, so shout at Carl.</font>"
		dat += "\n<br><b>- - - - - -</b><br>"

	dat += "<h1>IC Information</h1>"
	dat += "\n<br><b>- - - - - -</b><br>"
	dat += "\n<br><b><FONT color='red'>[title]</font></b><br>"

	if(rp_desc_toggle)
		dat += "<b>[rp_desc]</b>"
	else if(tutorial)
		dat += "<b>[tutorial]</b>"
	else
		dat += "<FONT color='grey'><b>Your job has no tutorial. This is a bug. Tell Carl.</b></font>"

	dat += "\n<br><b>- - -</b><br>"

	if(supervisors)
		dat += "<b>You answer to the following roles, in order of priority: <br>\
				<FONT color='green'>[supervisors]</font></b>"
	else
		dat += "<FONT color='grey'><b>You answer to none.</b></font>"

	dat += "\n<br><br>"

	if(give_bank_account)
		dat += "<FONT color='green'><b>You've been provided a nervelock account.</b></font>"
	else
		dat += "<FONT color='grey'><b>Your position is NOT given a nervelock account by default.</b></font>"

	dat += "\n<br>"

	if(noble_income)
		dat += "<b>You're entitled to a noble's stipend, once a day, at a rate of: (<FONT color='green'>[noble_income] mammon</font>)	</b>"
	else
		dat += "<FONT color='grey'><b>Your position is NOT given a noble's stipend.</b></font>"

	dat += "\n<br><b>- - - - - -</b><br>"

	if(rp_enforce)
		dat += "<b>[rp_enforce]</b>"
	else
		dat += "<FONT color='grey'><b>Your job has no enforced or otherwise encouraged actions. This is a bug. Tell Carl.</b></font>"

	dat += "\n<br><br>"

	if(rp_forbid)
		dat += "<b>[rp_forbid]</b>"
	else
		dat += "<FONT color='grey'><b>Your job has no foribdden or otherwise discouraged actions. This is a bug. Tell Carl.</b></font>"

	dat += "\n<br><b>- - - - - -</b><br>"

	var/datum/browser/popup = new(M, "mob_occupation", "Occupational Information", 640, 400) // Set up the popup browser window
	popup.set_content(dat.Join())
	popup.open()

/*
The procs and such used to display the above.
*/
/datum/job/proc/job_help_message(mob/M)
	to_chat(M, "<span class='boldannounce'>Your role in the realm has additional information attached to it. <a href=?src=[REF(src)];ShowJobStuff=1>(Click Here)</a></span>")

/datum/job/Topic(href, href_list)
	if(href_list["ShowJobStuff"])
		ShowJobStuff(usr)
	. = ..()
