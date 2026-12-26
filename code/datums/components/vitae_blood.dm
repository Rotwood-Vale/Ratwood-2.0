/datum/component/vitae_blood
	/// Vitae multiplier for blood lost
	var/vitae_per_blood = 1
	/// Are we in the process of refunding blood
	var/refunding = FALSE

/datum/component/vitae_blood/Initialize(vitae_per_blood = 1)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	src.vitae_per_blood = vitae_per_blood

/datum/component/vitae_blood/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_BLOOD_VOLUME_CHANGED, PROC_REF(on_blood_volume_changed))

/datum/component/vitae_blood/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_LIVING_BLOOD_VOLUME_CHANGED)

/datum/component/vitae_blood/proc/on_blood_volume_changed(mob/living/source, new_volume, old_volume, vitae_covers)
	SIGNAL_HANDLER
	if(refunding || !vitae_covers || new_volume >= old_volume || vitae_per_blood <= 0)
		return
	if(HAS_TRAIT(source, TRAIT_BLOODLOSS_IMMUNE))
		return
	var/covered = min(old_volume - new_volume, source.get_bloodpool() / vitae_per_blood)
	if(covered <= 0)
		return
	source.adjust_bloodpool(-covered * vitae_per_blood)
	refunding = TRUE
	source.set_blood_volume(new_volume + covered)
	refunding = FALSE
