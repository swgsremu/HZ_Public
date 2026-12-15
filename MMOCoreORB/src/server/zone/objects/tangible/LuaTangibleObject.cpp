/*
 * LuaTangibleObject.cpp
 *
 *  Created on: 24/01/2012
 *      Author: xyborn
 */

#include "LuaTangibleObject.h"
#include "server/zone/objects/tangible/TangibleObject.h"
#include "templates/params/PaletteColorCustomizationVariable.h"
#include "templates/customization/AssetCustomizationManagerTemplate.h"
#include "templates/appearance/PaletteTemplate.h"
#include "server/zone/objects/player/FactionStatus.h"
// SR2: Buff droid vendor - EnhancePack and Consumable Lua bindings
#include "server/zone/objects/tangible/pharmaceutical/EnhancePack.h"
#include "server/zone/objects/factorycrate/FactoryCrate.h"
#include "server/zone/objects/tangible/pharmaceutical/WoundPack.h"
#include "server/zone/objects/tangible/consumable/Consumable.h"

const char LuaTangibleObject::className[] = "LuaTangibleObject";

Luna<LuaTangibleObject>::RegType LuaTangibleObject::Register[] = {
		{ "_setObject", &LuaTangibleObject::_setObject },
		{ "_getObject", &LuaSceneObject::_getObject },
		{ "getOptionsBitmask", &LuaTangibleObject::getOptionsBitmask },
		{ "setOptionsBitmask", &LuaTangibleObject::setOptionsBitmask },
		{ "setPvpStatusBitmask", &LuaTangibleObject::setPvpStatusBitmask },
		{ "setPvpStatusBit", &LuaTangibleObject::setPvpStatusBit },
		{ "clearPvpStatusBit", &LuaTangibleObject::clearPvpStatusBit },
		{ "broadcastPvpStatusBitmask", &LuaTangibleObject::broadcastPvpStatusBitmask },
		{ "sendPvpStatusTo", &LuaTangibleObject::sendPvpStatusTo },
		{ "getPvpStatusBitmask", &LuaTangibleObject::getPvpStatusBitmask },
		{ "isChangingFactionStatus", &LuaTangibleObject::isChangingFactionStatus },
		{ "getFactionStatus", &LuaTangibleObject::getFactionStatus },
		{ "setFutureFactionStatus", &LuaTangibleObject::setFutureFactionStatus },
		{ "isOnLeave", &LuaTangibleObject::isOnLeave },
		{ "isOvert", &LuaTangibleObject::isOvert },
		{ "isCovert", &LuaTangibleObject::isCovert },
		{ "setCustomizationVariable", &LuaTangibleObject::setCustomizationVariable },
		{ "getPaletteColorCount", &LuaTangibleObject::getPaletteColorCount },
		{ "setConditionDamage", &LuaTangibleObject::setConditionDamage },
		{ "setMaxCondition", &LuaTangibleObject::setMaxCondition },
		{ "setFaction", &LuaTangibleObject::setFaction },
		{ "getFaction", &LuaTangibleObject::getFaction },
		{ "setFactionStatus", &LuaTangibleObject::setFactionStatus },
		{ "isImperial", &LuaTangibleObject::isImperial },
		{ "isRebel", &LuaTangibleObject::isRebel },
		{ "isNeutral", &LuaTangibleObject::isNeutral },
		{ "hasActiveArea", &LuaTangibleObject::hasActiveArea},
		{ "isInvisible", &LuaTangibleObject::isInvisible },
		{ "getLuaStringData", &LuaTangibleObject::getLuaStringData },
		{ "setLuaStringData", &LuaTangibleObject::setLuaStringData },
		{ "deleteLuaStringData", &LuaTangibleObject::deleteLuaStringData },
		{ "setOptionBit", &LuaTangibleObject::setOptionBit},
		{ "clearOptionBit", &LuaTangibleObject::clearOptionBit},
		{ "hasOptionBit", &LuaTangibleObject::hasOptionBit},
		{ "getCraftersName", &LuaTangibleObject::getCraftersName},
		{ "getJunkDealerNeeded", &LuaTangibleObject::getJunkDealerNeeded},
		{ "getJunkValue", &LuaTangibleObject::getJunkValue},
		{ "isBroken", &LuaTangibleObject::isBroken},
		{ "isSliced", &LuaTangibleObject::isSliced},
		{ "isNoTrade", &LuaTangibleObject::isNoTrade},
		{ "getMainDefender", &LuaTangibleObject::getMainDefender},
		{ "getConditionDamage", &LuaTangibleObject::getConditionDamage},
		{ "isActivated", &LuaTangibleObject::isActivated},
		// SR2: Buff droid vendor bindings
		{ "isEnhancePack", &LuaTangibleObject::isEnhancePack},
		{ "getEffectiveness", &LuaTangibleObject::getEffectiveness},
		{ "getEnhanceAttribute", &LuaTangibleObject::getEnhanceAttribute},
		{ "getEnhanceDuration", &LuaTangibleObject::getEnhanceDuration},
		{ "isFood", &LuaTangibleObject::isFood},
		{ "isWoundPack", &LuaTangibleObject::isWoundPack},
		{ "getWoundAttribute", &LuaTangibleObject::getWoundAttribute},
		{ "getWoundEffectiveness", &LuaTangibleObject::getWoundEffectiveness},
		{ "getConsumableNutrition", &LuaTangibleObject::getConsumableNutrition},
		{ "getUseCount", &LuaTangibleObject::getUseCount},
		{ "decreaseUseCount", &LuaTangibleObject::decreaseUseCount},
		// SR2: Factory crate bindings
		{ "isFactoryCrate", &LuaTangibleObject::isFactoryCrate},
		{ "extractObject", &LuaTangibleObject::extractObject},
		{ 0, 0 }
};

LuaTangibleObject::LuaTangibleObject(lua_State *L) : LuaSceneObject(L) {
#ifdef DYNAMIC_CAST_LUAOBJECTS
	realObject = dynamic_cast<TangibleObject*>(_getRealSceneObject());

	E3_ASSERT(!_getRealSceneObject() || realObject != nullptr);
#else
	realObject = static_cast<TangibleObject*>(lua_touserdata(L, 1));
#endif
}

LuaTangibleObject::~LuaTangibleObject(){
}

int LuaTangibleObject::_setObject(lua_State* L) {
	LuaSceneObject::_setObject(L);

#ifdef DYNAMIC_CAST_LUAOBJECTS
	auto obj = dynamic_cast<TangibleObject*>(_getRealSceneObject());

	if (realObject != obj)
		realObject = obj;

	E3_ASSERT(!_getRealSceneObject() || realObject != nullptr);
#else
	auto obj = static_cast<TangibleObject*>(lua_touserdata(L, -1));

	if (realObject != obj)
		realObject = obj;
#endif

	return 0;
}

int LuaTangibleObject::setCustomizationVariable(lua_State* L) {
	String type = lua_tostring(L, -2);
	int value = lua_tonumber(L, -1);

	Locker locker(realObject);

	realObject->setCustomizationVariable(type, value, true);

	return 0;
}

int LuaTangibleObject::getPaletteColorCount(lua_State* L) {
	String variableName = lua_tostring(L, -1);

	String appearanceFilename = realObject->getObjectTemplate()->getAppearanceFilename();
	VectorMap<String, Reference<CustomizationVariable*> > variables;
	AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, false);

	int colors = 0;

	for (int i = 0; i < variables.size(); ++i) {
		const String& varkey = variables.elementAt(i).getKey();

		if (varkey.contains(variableName)) {
			CustomizationVariable* customizationVariable = variables.get(varkey).get();

			if (customizationVariable == nullptr)
				continue;

			PaletteColorCustomizationVariable* palette = dynamic_cast<PaletteColorCustomizationVariable*>(customizationVariable);

			if (palette != nullptr) {
				const auto& paletteFileName = palette->getPaletteFileName();
				UniqueReference<PaletteTemplate*> paletteTemplate(TemplateManager::instance()->getPaletteTemplate(paletteFileName));

				if (paletteTemplate == nullptr)
					continue;

				colors = paletteTemplate->getColorCount();

				break;
			}
		}
	}

	lua_pushinteger(L, colors);

	return 1;
}

int LuaTangibleObject::setOptionsBitmask(lua_State* L) {
	uint32 bitmask = lua_tointeger(L, -1);

	realObject->setOptionsBitmask(bitmask, true);

	return 0;
}

int LuaTangibleObject::setPvpStatusBitmask(lua_State* L) {
	uint32 bitmask = lua_tointeger(L, -1);

	realObject->setPvpStatusBitmask(bitmask, true);

	return 0;
}

int LuaTangibleObject::setPvpStatusBit(lua_State* L) {
	uint32 bit = lua_tointeger(L, -1);

	realObject->setPvpStatusBit(bit, true);

	return 0;
}

int LuaTangibleObject::clearPvpStatusBit(lua_State* L) {
	uint32 bit = lua_tointeger(L, -1);

	realObject->clearPvpStatusBit(bit, true);

	return 0;
}

int LuaTangibleObject::getPvpStatusBitmask(lua_State* L) {
	uint32 bitmask = realObject->getPvpStatusBitmask();

	lua_pushinteger(L, bitmask);

	return 1;
}

int LuaTangibleObject::broadcastPvpStatusBitmask(lua_State* L) {
	realObject->broadcastPvpStatusBitmask();

	return 0;
}

int LuaTangibleObject::sendPvpStatusTo(lua_State* L) {
	CreatureObject* creature = (CreatureObject*) lua_touserdata(L, -1);

	if (creature == nullptr)
		return 0;

	realObject->sendPvpStatusTo(creature);

	return 0;
}

int LuaTangibleObject::isChangingFactionStatus(lua_State* L) {
	lua_pushboolean(L, realObject->getFutureFactionStatus() >= 0);

	return 1;
}

int LuaTangibleObject::setFutureFactionStatus(lua_State* L) {
	float status = lua_tonumber(L, -1);

	realObject->setFutureFactionStatus(status);

	return 0;
}

int LuaTangibleObject::getFactionStatus(lua_State* L) {
	lua_pushinteger(L, realObject->getFactionStatus());

	return 1;
}

int LuaTangibleObject::isOnLeave(lua_State* L) {
	lua_pushboolean(L, realObject->getFactionStatus() == FactionStatus::ONLEAVE);

	return 1;
}

int LuaTangibleObject::isOvert(lua_State* L) {
	lua_pushboolean(L, realObject->getFactionStatus() == FactionStatus::OVERT);

	return 1;
}

int LuaTangibleObject::isCovert(lua_State* L) {
	lua_pushboolean(L, realObject->getFactionStatus() == FactionStatus::COVERT);

	return 1;
}

int LuaTangibleObject::setConditionDamage(lua_State* L) {
	float damage = lua_tonumber(L, -1);

	Locker locker(realObject);

	realObject->setConditionDamage(damage, true);

	return 0;
}

int LuaTangibleObject::setMaxCondition(lua_State* L) {
	float damage = lua_tonumber(L, -1);

	realObject->setMaxCondition(damage, true);

	return 0;
}

int LuaTangibleObject::setFaction(lua_State* L){
	uint32 faction = lua_tointeger(L, -1);

	realObject->setFaction(faction);

	return 0;
}

int LuaTangibleObject::getFaction(lua_State* L){
	uint32 faction = realObject->getFaction();

	lua_pushinteger(L, faction);

	return 1;
}

int LuaTangibleObject::isImperial(lua_State* L){
	lua_pushboolean(L, realObject->isImperial());

	return 1;
}

int LuaTangibleObject::isRebel(lua_State* L){
	lua_pushboolean(L, realObject->isRebel());

	return 1;
}

int LuaTangibleObject::isNeutral(lua_State* L){
	lua_pushboolean(L, realObject->isNeutral());

	return 1;
}

int LuaTangibleObject::hasActiveArea(lua_State* L) {
	uint64 objectid = lua_tointeger(L, -1);

	bool res = realObject->hasActiveArea(objectid);

	lua_pushboolean(L, res);

	return 1;
}

int LuaTangibleObject::isInvisible(lua_State* L) {
	bool retVal = realObject->isInvisible();
	lua_pushboolean(L, retVal);

	return 1;
}

int LuaTangibleObject::setLuaStringData(lua_State *L) {
	Locker locker(realObject);

	String key = lua_tostring(L, -2);
	String data = lua_tostring(L, -1);

	realObject->setLuaStringData(key, data);
	return 0;
}

int LuaTangibleObject::deleteLuaStringData(lua_State* L) {
	Locker locker(realObject);

	String key = lua_tostring(L, -1);

	realObject->deleteLuaStringData(key);

	return 0;
}

int LuaTangibleObject::getLuaStringData(lua_State *L) {
	String key = lua_tostring(L, -1);
	String data = realObject->getLuaStringData(key);

	lua_pushstring(L, data.toCharArray());

	return 1;
}

int LuaTangibleObject::getOptionsBitmask(lua_State* L) {
	uint32 bitmask = realObject->getOptionsBitmask();

	lua_pushinteger(L, bitmask);

	return 1;
}

int LuaTangibleObject::setOptionBit(lua_State* L) {
	uint32 bit = lua_tointeger(L, -1);

	Locker locker(realObject);

	realObject->setOptionBit(bit, true);

	return 0;
}

int LuaTangibleObject::clearOptionBit(lua_State* L) {
	uint32 bit = lua_tointeger(L, -1);

	Locker locker(realObject);

	realObject->clearOptionBit(bit, true);

	return 0;
}

int LuaTangibleObject::hasOptionBit(lua_State* L) {
	uint32 bit = lua_tointeger(L, -1);

	bool retVal = realObject->getOptionsBitmask() & bit;
	lua_pushboolean(L, retVal);

	return 1;
}

int LuaTangibleObject::getCraftersName(lua_State* L) {
	lua_pushstring(L, realObject->getCraftersName().toCharArray());

	return 1;
}

int LuaTangibleObject::setFactionStatus(lua_State* L) {
	int status = lua_tointeger(L, -1);

	realObject->setFactionStatus(status);

	return 0;
}

int LuaTangibleObject::getJunkDealerNeeded(lua_State* L){
	int dealer = realObject->getJunkDealerNeeded();

	lua_pushinteger(L, dealer);

	return 1;
}

int LuaTangibleObject::getJunkValue(lua_State* L){
	int value = realObject->getJunkValue();

	lua_pushinteger(L, value);

	return 1;
}

int LuaTangibleObject::isBroken(lua_State* L){
	bool broken = realObject->isBroken();

	lua_pushboolean(L, broken);

	return 1;
}

int LuaTangibleObject::isSliced(lua_State* L){
	bool sliced = realObject->isSliced();

	lua_pushboolean(L, sliced);

	return 1;
}

int LuaTangibleObject::isNoTrade(lua_State* L){
	bool noTrade = realObject->isNoTrade();

	lua_pushboolean(L, noTrade);

	return 1;
}

int LuaTangibleObject::getMainDefender(lua_State* L) {
	Locker lock(realObject);

	SceneObject* defender = realObject->getMainDefender();

	if (defender == nullptr || !defender->isTangibleObject()) {
		lua_pushnil(L);
		return 1;
	}

	lua_pushlightuserdata(L, defender);

	return 1;
}

int LuaTangibleObject::getConditionDamage(lua_State* L){
	int conditionDamage = realObject->getConditionDamage();

	lua_pushinteger(L, conditionDamage);

	return 1;
}

int LuaTangibleObject::isActivated(lua_State* L){
	bool isActivated = (realObject->getOptionsBitmask() & OptionBitmask::ACTIVATED);

	lua_pushboolean(L, isActivated);

	return 1;
}

// SR2: Buff droid vendor - EnhancePack Lua bindings

int LuaTangibleObject::isEnhancePack(lua_State* L) {
	EnhancePack* pack = dynamic_cast<EnhancePack*>(realObject);

	lua_pushboolean(L, pack != nullptr);

	return 1;
}

int LuaTangibleObject::getEffectiveness(lua_State* L) {
	EnhancePack* pack = dynamic_cast<EnhancePack*>(realObject);

	if (pack == nullptr) {
		lua_pushnumber(L, 0);
		return 1;
	}

	lua_pushnumber(L, pack->getEffectiveness());

	return 1;
}

int LuaTangibleObject::getEnhanceAttribute(lua_State* L) {
	EnhancePack* pack = dynamic_cast<EnhancePack*>(realObject);

	if (pack == nullptr) {
		lua_pushinteger(L, -1);
		return 1;
	}

	lua_pushinteger(L, pack->getAttribute());

	return 1;
}

int LuaTangibleObject::getEnhanceDuration(lua_State* L) {
	EnhancePack* pack = dynamic_cast<EnhancePack*>(realObject);

	if (pack == nullptr) {
		lua_pushnumber(L, 0);
		return 1;
	}

	lua_pushnumber(L, pack->getDuration());

	return 1;
}

// SR2: Buff droid vendor - Consumable/food Lua bindings

int LuaTangibleObject::isFood(lua_State* L) {
	Consumable* consumable = dynamic_cast<Consumable*>(realObject);

	if (consumable == nullptr) {
		lua_pushboolean(L, false);
		return 1;
	}

	lua_pushboolean(L, consumable->isFood());

	return 1;
}

int LuaTangibleObject::getConsumableNutrition(lua_State* L) {
	Consumable* consumable = dynamic_cast<Consumable*>(realObject);

	if (consumable == nullptr) {
		lua_pushnumber(L, 0);
		return 1;
	}

	lua_pushnumber(L, consumable->getNewNutrition());

	return 1;
}

// SR2: Wound pack Lua bindings for droid vendor wound healing
int LuaTangibleObject::isWoundPack(lua_State* L) {
	WoundPack* pack = dynamic_cast<WoundPack*>(realObject);
	lua_pushboolean(L, pack != nullptr);
	return 1;
}

int LuaTangibleObject::getWoundAttribute(lua_State* L) {
	WoundPack* pack = dynamic_cast<WoundPack*>(realObject);
	if (pack == nullptr) {
		lua_pushinteger(L, -1);
		return 1;
	}
	lua_pushinteger(L, pack->getAttribute());
	return 1;
}

int LuaTangibleObject::getWoundEffectiveness(lua_State* L) {
	WoundPack* pack = dynamic_cast<WoundPack*>(realObject);
	if (pack == nullptr) {
		lua_pushnumber(L, 0);
		return 1;
	}
	lua_pushnumber(L, pack->getEffectiveness());
	return 1;
}

// SR2: Buff droid vendor - use count Lua bindings

int LuaTangibleObject::getUseCount(lua_State* L) {
	lua_pushinteger(L, realObject->getUseCount());

	return 1;
}

// Changed the decreaseUseCount code so that the sr_coins would be subtracted from purchases properly. 

int LuaTangibleObject::decreaseUseCount(lua_State* L) {
	if (realObject == nullptr)
		return 0;

	unsigned int decrementAmount = 1;

	if (lua_gettop(L) >= 2) {
		decrementAmount = (unsigned int)lua_tonumber(L, -1);
	}

	if (decrementAmount == 0)
		return 0;

	unsigned int useCount = realObject->getUseCount();

	if (decrementAmount > useCount)
		decrementAmount = useCount;

	Locker locker(realObject);

	realObject->decreaseUseCount(decrementAmount);

	return 0;
}

int LuaTangibleObject::isFactoryCrate(lua_State* L) {
	if (realObject == nullptr) {
		lua_pushboolean(L, false);
		return 1;
	}

	lua_pushboolean(L, realObject->isFactoryCrate());

	return 1;
}

int LuaTangibleObject::extractObject(lua_State* L) {
	if (realObject == nullptr || !realObject->isFactoryCrate()) {
		lua_pushnil(L);
		return 1;
	}

	FactoryCrate* crate = cast<FactoryCrate*>(realObject);

	if (crate == nullptr || crate->getUseCount() < 1) {
		lua_pushnil(L);
		return 1;
	}

	Locker locker(crate);

	Reference<TangibleObject*> extracted = crate->extractObject();

	if (extracted == nullptr) {
		lua_pushnil(L);
		return 1;
	}

	lua_pushlightuserdata(L, extracted.get());

	return 1;
}
