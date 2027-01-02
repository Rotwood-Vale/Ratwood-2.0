#define EXP_HOUSING_TREASURY_PATH experimental_housing_scoped_path("modular_experimental/data/housing", "treasury.json")

/datum/fund/housing

/obj/structure/roguemachine/vaultbank/housing
	name = "\improper LAND REGISTRY JAWBANK"
	desc = "The coffers of the Land Registry, charged with keeping the rents and dues of the Crown's holdings."
	alert_jobs = list("Landwarden")
	alert_location = "the Land Registry"
	bash_floor = 500
	lump_payout = 100
	supports_loans = FALSE

/obj/structure/roguemachine/vaultbank/housing/Initialize(mapload)
	. = ..()
	if(SStreasury?.housing_fund)
		update_icon()

/obj/structure/roguemachine/vaultbank/housing/disburse(mob/living/carbon/human/user, list/params)
	. = ..()
	update_icon()

/obj/structure/roguemachine/vaultbank/housing/get_fund_id()
	return "housing"

/obj/structure/roguemachine/vaultbank/housing/get_faction_label()
	return "the Land Registry"

/obj/structure/roguemachine/vaultbank/housing/can_issue_loan(mob/user)
	return FALSE

/obj/structure/roguemachine/vaultbank/housing/can_withdraw(mob/user, amount)
	return experimental_housing_is_landwarden(user)

/obj/structure/roguemachine/vaultbank/housing/get_authority_label()
	return "the Landwarden"

/obj/structure/roguemachine/vaultbank/housing/enforce_placement()
	return

/obj/structure/roguemachine/vaultbank/housing/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/roguecoin) && !istype(I, /obj/item/roguecoin/gilbranze) && !istype(I, /obj/item/roguecoin/inqcoin) && user.canUseTopic(src, BE_CLOSE) && user.is_holding(I) && length(SShousing.get_payable_rent_properties(user)))
		var/choice = alert(user, "Apply these coins to a property account or deposit them into the registry's coffers?", "Land Registry", "Pay housing dues", "General deposit", "Cancel")
		if(QDELETED(src) || QDELETED(I) || QDELETED(user) || !user.canUseTopic(src, BE_CLOSE) || !user.is_holding(I))
			return
		if(choice == "Pay housing dues")
			SShousing.accept_rent_coins(src, I, user)
			return
		if(choice != "General deposit")
			return
	return ..()

/datum/controller/subsystem/treasury
	var/list/housing_rent_paid = list()

/datum/controller/subsystem/treasury/proc/read_housing_fund_data(path)
	if(!fexists(path))
		return null
	var/list/data = safe_json_decode(file2text(path))
	if(!islist(data) || data["version"] != 1)
		return null
	var/balance = data["balance"]
	if(!isnum(balance) || balance < 0 || balance != round(balance))
		return null
	// Old treasury saves contain only the balance.
	if(isnull(data["rent_paid"]))
		data["rent_paid"] = list()
	var/list/paid = data["rent_paid"]
	if(!islist(paid))
		return null
	for(var/lease_id in paid)
		if(!istext(lease_id) || !isnum(paid[lease_id]) || paid[lease_id] < 0 || paid[lease_id] != round(paid[lease_id]))
			return null
	return data

/datum/controller/subsystem/treasury/proc/load_housing_fund()
	var/path = EXP_HOUSING_TREASURY_PATH
	var/backup_path = "[path].backup.tmp"
	var/list/data = read_housing_fund_data(path)
	if(!data)
		if(!fexists(path) && !fexists(backup_path))
			return new /datum/fund/housing("Land Registry", null, 0, CURRENCY_MAMMON)
		data = read_housing_fund_data(backup_path)
		if(!data)
			log_world("EXPERIMENTAL HOUSING: Could not read the housing treasury. The Jawbank will remain unbound.")
			return null
		if(fexists(path) && !fdel(path))
			return null
		if(!fcopy(backup_path, path) || file2text(path) != file2text(backup_path))
			log_world("EXPERIMENTAL HOUSING: Could not restore the housing treasury backup.")
			return null
	if(fexists(backup_path))
		fdel(backup_path)
	housing_rent_paid = data["rent_paid"]
	return new /datum/fund/housing("Land Registry", null, data["balance"], CURRENCY_MAMMON)

// Both the cash and the rent credit must be committed together.
/datum/controller/subsystem/treasury/proc/persist_housing_fund_balance(balance, list/rent_paid)
	if(!isnum(balance) || balance < 0 || balance != round(balance))
		return FALSE
	if(isnull(rent_paid))
		rent_paid = housing_rent_paid
	var/path = EXP_HOUSING_TREASURY_PATH
	var/temp_path = "[path].tmp"
	var/backup_path = "[path].backup.tmp"
	if(fexists(temp_path) && !fdel(temp_path))
		return FALSE
	if(!text2file(json_encode(list("version" = 1, "balance" = balance, "rent_paid" = rent_paid)), temp_path))
		return FALSE
	var/verify_text = file2text(temp_path)
	var/list/staged = read_housing_fund_data(temp_path)
	if(!staged || staged["balance"] != balance)
		fdel(temp_path)
		return FALSE
	if(fexists(path))
		if(fexists(backup_path) && !fdel(backup_path))
			fdel(temp_path)
			return FALSE
		if(!fcopy(path, backup_path) || !fdel(path))
			fdel(temp_path)
			return FALSE
	if(!fcopy(temp_path, path) || file2text(path) != verify_text)
		if(fexists(path))
			fdel(path)
		if(fexists(backup_path))
			fcopy(backup_path, path)
		fdel(temp_path)
		log_world("EXPERIMENTAL HOUSING: Failed to save housing treasury.")
		return FALSE
	fdel(temp_path)
	if(fexists(backup_path))
		fdel(backup_path)
	return TRUE

/datum/controller/subsystem/treasury/proc/get_housing_rent_paid(lease_id)
	if(!istext(lease_id))
		return 0
	return housing_rent_paid[lease_id] || 0

/datum/controller/subsystem/treasury/proc/credit_housing_rent(lease_id, property_id, amount, mob/living/user, payment_kind = "Rent")
	if(!housing_fund || !istext(lease_id) || !length(lease_id) || !isnum(amount) || amount <= 0 || amount != round(amount))
		return FALSE
	var/list/paid = housing_rent_paid.Copy()
	paid[lease_id] = get_housing_rent_paid(lease_id) + amount
	if(!persist_housing_fund_balance(housing_fund.balance + amount, paid))
		return FALSE
	housing_rent_paid = paid
	housing_fund.balance += amount
	log_fund_entry(new /datum/treasury_entry("mint", null, housing_fund, amount, "[payment_kind] [lease_id] ([property_id]) paid by [user.real_name]"))
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] paid [amount]m for [payment_kind] account '[lease_id]' of '[property_id]'.")
	return TRUE

#undef EXP_HOUSING_TREASURY_PATH
